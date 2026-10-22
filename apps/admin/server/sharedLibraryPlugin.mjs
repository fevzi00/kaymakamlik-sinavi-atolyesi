import {resolve} from 'node:path';
import {createSharedStore} from './sharedStore.mjs';
import {serveSourcePdf} from './sourcePdfService.mjs';

// Same-origin, loopback-only development service. Never included in the mobile app or dist.
export function sharedLibraryPlugin(){return {
  name:'shared-workshop-library',
  configureServer(server){
    let storePromise;
    const store=()=>storePromise??=Promise.all([
      server.ssrLoadModule('/src/library/library.ts'),server.ssrLoadModule('/src/library/sharedMerge.ts'),
    ]).then(([library,merge])=>createSharedStore(resolve(server.config.root,'../../.local/admin-library'),library.validateLibrary,merge.mergeBrowserLibrary,merge.sameValue));
    server.middlewares.use(async(req,res,next)=>{
      if(!req.url?.startsWith('/__workshop/'))return next();
      res.setHeader('Content-Type','application/json; charset=utf-8');res.setHeader('Cache-Control','no-store');
      const send=(status,data)=>{res.statusCode=status;res.end(JSON.stringify(data));};
      const remote=req.socket.remoteAddress;
      if(!['127.0.0.1','::1','::ffff:127.0.0.1'].includes(remote))return send(403,{error:'Yalnız bu bilgisayardan erişilebilir.'});
      const host=req.headers.host??'';
      if(!/^(localhost|127\.0\.0\.1|\[::1\]):\d+$/.test(host))return send(403,{error:'Geçersiz yerel adres.'});
      if(req.headers.origin && req.headers.origin!==`http://${host}`)return send(403,{error:'Farklı adresten kayıt isteği reddedildi.'});
      try{
        if(await serveSourcePdf(req,res,resolve(server.config.root,'../../.local/source-pdfs.json')))return;
        const db=await store();
        if(req.method==='GET'&&req.url==='/__workshop/library')return send(200,{library:await db.read()});
        if(req.method==='GET'&&req.url==='/__workshop/recovery')return send(200,{library:await db.recovery().catch(e=>{if(e.code==='ENOENT')return null;throw e;})});
        if(req.method!=='POST'||!['/__workshop/connect','/__workshop/save'].includes(req.url))return send(404,{error:'İşlem bulunamadı.'});
        if(req.headers['x-workshop-client']!=='admin-v1'||!req.headers['content-type']?.startsWith('application/json'))return send(403,{error:'Geçersiz kayıt isteği.'});
        const chunks=[];let size=0;
        for await(const chunk of req){size+=chunk.length;if(size>30*1024*1024)return send(413,{error:'Kütüphane en fazla 30 MB olabilir.'});chunks.push(chunk);}
        const body=JSON.parse(Buffer.concat(chunks).toString('utf8'));
        if(req.url==='/__workshop/connect')return send(200,{library:await db.connect(body.library)});
        if(!Number.isSafeInteger(body.expectedRevision)||typeof body.preserve!=='boolean')return send(400,{error:'Geçersiz kayıt sürümü.'});
        return send(200,{library:await db.save(body.library,body.expectedRevision,body.preserve)});
      }catch(e){const pdf=req.url?.startsWith('/__workshop/source-pdf/');send(e.code==='ENOENT'&&pdf?404:e.status??400,{error:e.code==='ENOENT'?(pdf?'PDF bu bilgisayarda bulunamadı. Kaynak dosyasının konumunu kontrol et.':'Ortak kayıt dosyası bulunamadı. Tarayıcı kayıtların korunuyor.'):String(e.message??e)});}
    });
  },
};}

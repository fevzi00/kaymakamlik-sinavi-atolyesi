import {mkdir,writeFile,access} from 'node:fs/promises';
import {createHash} from 'node:crypto';
const root='.local/source-review-20261013c';await mkdir(root,{recursive:true});
const fallbacks={
 '2709':'https://www.csgb.gov.tr/Media/smle4xok/t%C3%BCrkiye-cumhuriyeti-anayasas%C4%B1.pdf',
 '657':'https://www.csgb.gov.tr/Media/xmcphftj/657-say%C4%B1l%C4%B1-devlet-memurlar%C4%B1-kanunu.pdf',
};
const ids=process.argv.slice(2).length?process.argv.slice(2):['2709','657','2577','2942','5442','5393','5302','3071','4982','6698','442'];
if(ids.some(id=>!/^\d+$/.test(id)))throw new Error('Numeric law id required');
await Promise.all(ids.map(async id=>{
 const path=`${root}/${id}.pdf`;
 try{await access(path);console.log(`${id}: already saved`);return;}catch{}
 const url=fallbacks[id]??`https://www.mevzuat.gov.tr/MevzuatMetin/1.5.${id}.pdf`;
 try{
  const r=await fetch(url,{signal:AbortSignal.timeout(18000)});
  if(!r.ok)throw new Error(`HTTP ${r.status}`);
  const b=Buffer.from(await r.arrayBuffer());
  if(b.length>30_000_000||b.subarray(0,5).toString()!=='%PDF-')throw new Error('not PDF');
  await writeFile(path,b);
  console.log(JSON.stringify({id,path,url,bytes:b.length,sha256:createHash('sha256').update(b).digest('hex')}));
 }catch(e){console.log(JSON.stringify({id,error:String(e)}));process.exitCode=1;}
}));

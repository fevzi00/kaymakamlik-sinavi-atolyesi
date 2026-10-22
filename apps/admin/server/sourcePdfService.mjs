import {readFile,stat} from 'node:fs/promises';
import {createReadStream} from 'node:fs';

export const suppliedPdfIds=Object.freeze(['turkey-economy','administrative-2026','administrative-citlak','history','human-rights','mih-selection']);
export function sourcePdfId(url){
 const match=/^\/__workshop\/source-pdf\/([a-z0-9-]+)$/.exec(url??'');
 return match&&suppliedPdfIds.includes(match[1])?match[1]:null;
}
/** Call only after the shared middleware's loopback, host and origin checks. */
export async function serveSourcePdf(req,res,registryPath){
 const id=sourcePdfId(req.url);
 if(!id||!['GET','HEAD'].includes(req.method))return false;
 // Only trusted local configuration supplies a path. The request can never choose a filesystem path.
 const registry=JSON.parse(await readFile(registryPath,'utf8'));
 const path=registry[id];
 if(typeof path!=='string'||!path.toLowerCase().endsWith('.pdf'))throw new Error('PDF kaynağı bu bilgisayarda tanımlanmamış.');
 const info=await stat(path);
 if(!info.isFile())throw new Error('PDF kaynağı bulunamadı.');
 res.statusCode=200;
 res.setHeader('Content-Type','application/pdf');
 res.setHeader('Content-Disposition',`inline; filename="${id}.pdf"`);
 res.setHeader('Content-Length',String(info.size));
 res.setHeader('X-Content-Type-Options','nosniff');
 if(req.method==='HEAD'){res.end();return true;}
 const stream=createReadStream(path);
 stream.on('error',()=>res.destroy());
 res.on('close',()=>stream.destroy());
 stream.pipe(res);
 return true;
}

import {mkdir,writeFile} from 'node:fs/promises';
import {createHash} from 'node:crypto';
const root='.local/source-review-20261013b';
await mkdir(root,{recursive:true});
for(const law of [4734,4735]){
 const url=`https://dosyalar.kik.gov.tr/genel/IhaleGovTr/Kanunlar/${law}.docx`;
 const r=await fetch(url,{signal:AbortSignal.timeout(20000)});
 if(!r.ok)throw new Error(`HTTP ${r.status}: ${law}`);
 const data=Buffer.from(await r.arrayBuffer());
 if(data.length>20_000_000||data.subarray(0,2).toString()!=='PK')throw new Error('Beklenen DOCX dosyası gelmedi.');
 const path=`${root}/${law}.docx`;
 await writeFile(path,data);
 console.log(JSON.stringify({law,url,path,bytes:data.length,sha256:createHash('sha256').update(data).digest('hex')}));
}

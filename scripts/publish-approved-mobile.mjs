import {mkdir,writeFile,copyFile} from 'node:fs/promises';
import {fileURLToPath} from 'node:url';
import {resolve,join} from 'node:path';
import {validateLibrary} from '../apps/admin/src/library/library.ts';
import {buildMobilePackage,mobileCandidates} from '../apps/admin/src/mobilePublication.ts';

const root=resolve(fileURLToPath(new URL('..',import.meta.url)));
const endpoint='http://localhost:5173/__workshop/';
async function request(path,body){
 const response=await fetch(endpoint+path,{method:body?'POST':'GET',headers:body?{'Content-Type':'application/json','X-Workshop-Client':'admin-v1'}:undefined,body:body?JSON.stringify(body):undefined});
 const data=await response.json();if(!response.ok)throw new Error(data.error??'Ortak kayıt işlemi başarısız.');return validateLibrary(data.library);
}
const library=await request('library');
const selected=mobileCandidates(library).map(i=>i.key);
const built=await buildMobilePackage(library,selected);
const dir=join(root,'.local','releases');await mkdir(dir,{recursive:true});
const path=join(dir,`${built.package.package_id}-v${built.package.version}.json`);
// Keep both a recovery library and the checked artifact before committing the version.
await writeFile(join(dir,`library-before-v${built.package.version}-${library.revision}.json`),JSON.stringify(library,null,2),{flag:'wx'});
await writeFile(path,JSON.stringify(built.package,null,2),{flag:'wx'});
await request('save',{library:{...library,mobilePublication:built.publication},expectedRevision:library.revision,preserve:false});
const asset=join(root,'apps','kaymakam_app','assets','content','approved-kaymakam.json');
await mkdir(resolve(asset,'..'),{recursive:true});await copyFile(path,asset);
const modes={};const subjects={};for(const i of built.package.items){const p=i.payload;modes[p.production_mode]=(modes[p.production_mode]??0)+1;subjects[p.subject]=(subjects[p.subject]??0)+1;}
console.log(JSON.stringify({artifact:path,asset,packageId:built.package.package_id,version:built.package.version,items:built.package.items.length,modes,subjects,checksum:built.package.checksum},null,2));

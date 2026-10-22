import {preparedSourceSpecs} from '../apps/admin/src/content/sourceCatalog.ts';
import {buildAuthoredPackage} from '../apps/admin/src/content/authoredPackage.ts';
import {installAuthoredWorkspace} from '../apps/admin/src/content/installPackage.ts';
import {validateLibrary} from '../apps/admin/src/library/library.ts';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';

const url='http://localhost:5173/__workshop/';
async function request(path,body) {
 const response=await fetch(url+path,{method:body?'POST':'GET',headers:body?{'Content-Type':'application/json','X-Workshop-Client':'admin-v1'}:undefined,body:body?JSON.stringify(body):undefined});
 const data=await response.json();
 if(!response.ok)throw new Error(data.error??`HTTP ${response.status}`);
 return validateLibrary(data.library);
}
const before=await request('library');
const mobilePath='apps/kaymakam_app/assets/content/approved-kaymakam.json';
const mobileHash=()=>createHash('sha256').update(readFileSync(mobilePath)).digest('hex');
const beforeMobileHash=mobileHash();
let next=before;
const added=[];
for(const spec of preparedSourceSpecs) {
 if(next.workspaces[`${spec.id}-workspace`]) continue;
 const workspace=buildAuthoredPackage(spec);
 next=installAuthoredWorkspace(next,spec.id,workspace);
 added.push({id:spec.id,course:spec.course,topic:spec.topic,total:workspace.drafts.length,quiz:workspace.drafts.filter(d=>d.productionMode==='quiz').length});
}
if(!added.length){console.log('Tüm kaynaklı paketler zaten var; kararlar ve düzenlemeler korundu.');process.exit(0);}
next={...next,selectedId:before.selectedId};
// Compare-and-swap: never overwrite reviews performed while authoring.
const saved=await request('save',{library:next,expectedRevision:before.revision,preserve:false});
for(const [id,w] of Object.entries(before.workspaces))assert.deepEqual(saved.workspaces[id],w,`Eski içerik değişti: ${id}`);
assert.deepEqual(saved.mobilePublication,before.mobilePublication,'Yayın kaydı değişmemelidir.');
assert.equal(mobileHash(),beforeMobileHash,'Mobil içerik dosyası değişmemelidir.');
for(const p of added)assert.ok(saved.workspaces[`${p.id}-workspace`].drafts.every(d=>d.status==='draft'&&!d.archived),'Yeni içerik otomatik onaylanamaz.');
console.log(JSON.stringify({beforeRevision:before.revision,revision:saved.revision,added,
 newDrafts:added.reduce((n,p)=>n+p.total,0),preservedWorkspaces:Object.keys(before.workspaces).length,
 mobileFileUnchanged:true,publishedVersion:saved.mobilePublication?.version??null},null,2));

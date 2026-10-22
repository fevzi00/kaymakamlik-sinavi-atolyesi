import assert from 'node:assert/strict';
import {updateNode,validateLibrary} from '../apps/admin/src/library/library.ts';
const endpoint='http://localhost:5173/__workshop/';
async function request(path,body){const r=await fetch(endpoint+path,{method:body?'POST':'GET',headers:body?{'Content-Type':'application/json','X-Workshop-Client':'admin-v1'}:undefined,body:body?JSON.stringify(body):undefined});const d=await r.json();if(!r.ok)throw new Error(d.error);return validateLibrary(d.library);}
const before=await request('library');
const key='pdf-20261013-local-new-workspace';
if(before.workspaces[key]?.course==='Türkiye’de Mahalli İdareler'){console.log('Mahallî idareler tek ders altında; değişiklik yok.');process.exit(0);}
assert.equal(before.workspaces[key]?.course,'Mahallî İdareler','Kullanıcının ders adını değiştirmemelidir.');
const sub=before.nodes.find(n=>n.id===key);
const topic=before.nodes.find(n=>n.id===sub.parentId);
const course=before.nodes.find(n=>n.kind==='course'&&n.title==='Türkiye’de Mahalli İdareler');
assert.ok(course);
let next=updateNode(before,topic.id,topic.title,course.id);
if(!next.nodes.some(n=>n.parentId===topic.parentId))next.nodes=next.nodes.filter(n=>n.id!==topic.parentId);
assert.deepEqual(next.workspaces[key].drafts,before.workspaces[key].drafts);
for(const [id,w] of Object.entries(before.workspaces))if(id!==key)assert.deepEqual(next.workspaces[id],w);
const saved=await request('save',{library:next,expectedRevision:before.revision,preserve:false});
console.log(JSON.stringify({revision:saved.revision,course:saved.workspaces[key].course,drafts:saved.workspaces[key].drafts.length}));

import {approveActiveForPublication} from '../apps/admin/src/bulkApproval.ts';
import {buildMobilePackage,mobileCandidates} from '../apps/admin/src/mobilePublication.ts';
import {validateLibrary} from '../apps/admin/src/library/library.ts';
import assert from 'node:assert/strict';
const authorization='14 Ekim 2026 kullanıcı kararı: gerekli incelemeleri yaptım ve tüm soruların onaylanıp yayına alınmasına karar verdim.';
const endpoint='http://localhost:5173/__workshop/';
async function request(path,body){
 const r=await fetch(endpoint+path,{method:body?'POST':'GET',headers:body?{'Content-Type':'application/json','X-Workshop-Client':'admin-v1'}:undefined,body:body?JSON.stringify(body):undefined});
 const d=await r.json();if(!r.ok)throw new Error(d.error??`HTTP ${r.status}`);return validateLibrary(d.library);
}
const before=await request('library'),at=new Date().toISOString();
const result=approveActiveForPublication(before,authorization,at);
// Full export preflight before ANY approval mutation: size, source dates, keys, checksum.
const built=await buildMobilePackage(result.library,mobileCandidates(result.library).map(i=>i.key),at);
if(!process.argv.includes('--apply')){
 console.log(JSON.stringify({dryRun:true,revision:before.revision,toApprove:result.changedKeys.length,total:result.total,
  proposedVersion:built.package.version,bytes:Buffer.byteLength(JSON.stringify(built.package,null,2)),authorization},null,2));
}else if(!result.changedKeys.length){console.log('Bütün aktif kayıtlar zaten onaylı; hiçbir kayıt değişmedi.');}
else{
 const saved=await request('save',{library:result.library,expectedRevision:before.revision,preserve:false});
 assert.deepEqual(saved.mobilePublication,before.mobilePublication);
 for(const [id,w] of Object.entries(before.workspaces)){
  assert.deepEqual(saved.workspaces[id].drafts.map(d=>{const {status,editorialReview,...rest}=d;return rest;}),w.drafts.map(d=>{const {status,editorialReview,...rest}=d;return rest;}));
  for(const old of w.drafts.filter(d=>d.archived))assert.deepEqual(saved.workspaces[id].drafts.find(d=>d.id===old.id),old);
 }
 assert.deepEqual(saved.nodes,before.nodes);assert.equal(saved.selectedId,before.selectedId);
 console.log(JSON.stringify({revision:saved.revision,approvedNow:result.changedKeys.length,totalApproved:result.total,
  authorization,at,notesAndContentPreserved:true,mobileNotYetPublished:true},null,2));
}

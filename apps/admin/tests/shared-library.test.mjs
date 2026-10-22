import {test} from 'node:test';
import assert from 'node:assert/strict';
import {mkdtemp,writeFile,readFile,readdir,rm} from 'node:fs/promises';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {Readable} from 'node:stream';
import {createSharedStore} from '../server/sharedStore.mjs';
import {sharedLibraryPlugin} from '../server/sharedLibraryPlugin.mjs';
import {validateLibrary} from '../src/library/library.ts';
import {mergeBrowserLibrary,sameValue} from '../src/library/sharedMerge.ts';
import {installMissingPrepared} from '../src/content/preparedCatalog.ts';
import {reviewItems,saveReview,deleteReview} from '../src/review.ts';

function fixture(){return installMissingPrepared({schema:1,revision:0,selectedId:null,nodes:[],workspaces:{},recoveries:{},sources:[],links:{}});}
function approve(l,n=0){const item=reviewItems(l).filter(i=>i.draft.options.length===5)[n];return saveReview(l,item,item.draft,'Kontrol edildi','approved');}

test('an older untouched browser cannot revoke approvals, edits or archives in the shared library',()=>{
 const pristine=fixture();let canonical=approve(pristine);const item=reviewItems(canonical)[2];canonical=deleteReview(canonical,item,item.draft,'Çıkarılacak');
 const before=structuredClone(canonical);
 assert.deepEqual(mergeBrowserLibrary(canonical,pristine,canonical),canonical);
 assert.deepEqual(canonical,before);
});
test('a new browser decision merges without losing independent decisions; conflicting edits stop the entire migration',()=>{
 const base=fixture();const shared=approve(base,0);const local=approve(base,1);
 const merged=mergeBrowserLibrary(shared,local,base);
 assert.equal(reviewItems(merged).filter(i=>i.draft.status==='approved').length,2);
 let conflict=structuredClone(shared);const item=reviewItems(conflict).find(i=>i.draft.status==='approved');
 conflict=saveReview(conflict,item,item.draft,'Farklı karar notu','review');
 assert.throws(()=>mergeBrowserLibrary(shared,conflict,base),/İki kopya da korundu/);
 assert.equal(reviewItems(shared).filter(i=>i.draft.status==='approved').length,1);
});
test('shared file persists across store restarts, takes recoverable snapshots and rejects stale simultaneous saves',async()=>{
 const dir=await mkdtemp(join(tmpdir(),'exam-shared-test-'));
 try{
  const initial=fixture();await writeFile(join(dir,'library.json'),JSON.stringify(initial));await writeFile(join(dir,'baseline.json'),JSON.stringify(initial));
  const db=createSharedStore(dir,validateLibrary,mergeBrowserLibrary,sameValue);
  const a=approve(initial,0),b=approve(initial,1);
  const results=await Promise.allSettled([db.save(a,0,false),db.save(b,0,false)]);
  assert.equal(results.filter(x=>x.status==='fulfilled').length,1,results.filter(x=>x.status==='rejected').map(x=>String(x.reason)).join('\n'));
  assert.equal(results.find(x=>x.status==='rejected').reason.status,409);
  const saved=await db.read();assert.equal(saved.revision,1);
  assert.equal(reviewItems(saved).filter(i=>i.draft.status==='approved').length,1);
  const reopened=createSharedStore(dir,validateLibrary,mergeBrowserLibrary,sameValue);
  assert.deepEqual(await reopened.read(),saved);
  const combined=await reopened.connect(b);assert.equal(combined.revision,2);
  assert.equal(reviewItems(combined).filter(i=>i.draft.status==='approved').length,2);
  assert.ok((await readdir(join(dir,'backups'))).some(f=>f.startsWith('browser-')));
  assert.ok((await readdir(join(dir,'backups'))).some(f=>f.startsWith('previous-')));
  await reopened.save(initial,2,true);
  assert.deepEqual(await reopened.recovery(),combined);
  const corrupt={...initial,nodes:[]};await assert.rejects(()=>reopened.save(corrupt,3,false));
  assert.equal((await reopened.read()).revision,3);
 }finally{await rm(dir,{recursive:true,force:true});}
});
test('failed browser migration saves the browser snapshot but leaves the shared file byte-for-byte intact',async()=>{
 const dir=await mkdtemp(join(tmpdir(),'exam-shared-conflict-'));
 try{
  const base=fixture(),shared=approve(base);const raw=JSON.stringify(shared);
  await writeFile(join(dir,'library.json'),raw);await writeFile(join(dir,'baseline.json'),JSON.stringify(base));
  const item=reviewItems(shared).find(i=>i.draft.status==='approved');const local=saveReview(shared,item,item.draft,'Çelişkili not','review');
  const db=createSharedStore(dir,validateLibrary,mergeBrowserLibrary,sameValue);
  await assert.rejects(()=>db.connect(local),/Çakışan kayıtlar/);
  assert.equal(await readFile(join(dir,'library.json'),'utf8'),raw);
  const backups=await readdir(join(dir,'backups'));assert.equal(backups.length,1);
  assert.deepEqual(JSON.parse(await readFile(join(dir,'backups',backups[0]),'utf8')),local);
 }finally{await rm(dir,{recursive:true,force:true});}
});
test('middleware rejects remote access, forged origins, and writes without the application header',async()=>{
 let handle;const never=async()=>{throw new Error('Storage should not be called');};
 sharedLibraryPlugin().configureServer({config:{root:'.'},middlewares:{use:fn=>handle=fn},ssrLoadModule:async()=>({validateLibrary:never})});
 async function call(headers,remote='127.0.0.1'){
  const req=Readable.from([]);Object.assign(req,{headers,socket:{remoteAddress:remote},url:'/__workshop/save',method:'POST'});
  let result;const res={setHeader(){},statusCode:0,end(text){result={status:this.statusCode,body:JSON.parse(text)};}};
  await handle(req,res,()=>assert.fail('unexpected next'));return result;
 }
 assert.equal((await call({host:'localhost:5173'},'192.168.1.2')).status,403);
 assert.equal((await call({host:'evil.example:5173'})).status,403);
 assert.equal((await call({host:'localhost:5173',origin:'https://evil.example'})).status,403);
 assert.equal((await call({host:'localhost:5173','content-type':'application/json'})).status,403);
});

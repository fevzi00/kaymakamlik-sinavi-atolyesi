import test from 'node:test';
import assert from 'node:assert/strict';
import {finalBatchSpecs} from '../src/content/final-batch/index.ts';
import {buildAuthoredPackage} from '../src/content/authoredPackage.ts';
import {preparedCatalog,preparedTotal,installMissingPrepared} from '../src/content/preparedCatalog.ts';
import {contentProductionClosure,closedPreparedInventory} from '../src/content/productionClosure.ts';
import {installAuthoredWorkspace} from '../src/content/installPackage.ts';
import {emptyWorkspace} from '../src/editorial.ts';
import {migrateWorkspace} from '../src/library/library.ts';
import {reviewItems,reviewBlockers,relevantEvidence} from '../src/review.ts';

const ws=finalBatchSpecs.map(buildAuthoredPackage),ds=ws.flatMap(w=>w.drafts);
const norm=s=>s.normalize('NFC').toLocaleLowerCase('tr').replace(/\s+/gu,' ').trim();
const byId=new Map(ds.map(d=>[d.id,d]));
const answer=(pack,mode,n,value)=>assert.equal(byId.get(`final-20261013-${pack}-${mode}-${n}`)?.answer,String(value));

test('final batch: 12 fixed packs, 288 activities, 108 classic, six modes and three levels',()=>{
 assert.equal(finalBatchSpecs.length,12);assert.equal(ds.length,288);
 assert.equal(ds.filter(d=>d.productionMode==='quiz').length,108);
 assert.equal(new Set(ds.map(d=>d.id)).size,288);assert.equal(new Set(ds.map(d=>norm(d.prompt))).size,288);
 for(const w of ws){
  assert.equal(w.drafts.length,24);assert.match(w.productionPlanReason,/yeni üretim kapalıdır/u);
  for(const mode of ['quiz','trueFalse','fillBlank','flashcard','recall','compass']){
   const group=w.drafts.filter(d=>d.productionMode===mode);
   assert.equal(group.length,mode==='quiz'?9:3);
   assert.deepEqual([...new Set(group.map(d=>d.difficulty))].sort(),[1,2,3]);
   if(mode==='quiz'||mode==='compass'){
    const counts=Array.from({length:5},(_,i)=>group.filter(d=>d.options.indexOf(d.answer)===i).length);
    assert.ok(Math.max(...counts)-Math.min(...counts)<=1);
   }
  }
  for(const d of w.drafts){
   assert.equal(d.status,'draft');assert.ok(!d.archived&&!d.editorialReview);
   assert.ok(d.sourceReference&&d.learningObjective&&d.explanation);
   assert.ok(relevantEvidence(w,d),d.id);assert.deepEqual(reviewBlockers(d,ds),[],d.id);
   if(d.options.length)assert.equal(d.options.filter(o=>o===d.answer).length,1);
   if(d.productionMode==='fillBlank')assert.equal((d.prompt.match(/___/gu)??[]).length,1);
  }
 }
});
test('production closed inventory prevents accidental package or row count growth, not human editorial decisions',()=>{
 assert.equal(contentProductionClosure.status,'closed');assert.equal(preparedTotal,3374);
 assert.deepEqual(preparedCatalog.map(({id,count})=>({id,count})),closedPreparedInventory);
 assert.equal(preparedCatalog.length,87);
 assert.equal(contentProductionClosure.finalActivities,ds.length);
 assert.equal(contentProductionClosure.finalClassicQuestions,108);
});
test('final draft roots have no technical conflicts with the entire prepared catalog',()=>{
 const bank=installMissingPrepared(migrateWorkspace(emptyWorkspace()));
 const peers=reviewItems(bank).map(i=>i.draft);
 for(const d of ds)assert.deepEqual(reviewBlockers(d,peers),[],d.id);
});
test('reopening a final pack preserves edits, approval, note, archive and removed row',()=>{
 const spec=finalBatchSpecs[0],id=`${spec.id}-workspace`;
 const bank=installAuthoredWorkspace(migrateWorkspace(emptyWorkspace()),spec.id,buildAuthoredPackage(spec));
 const w=bank.workspaces[id];w.drafts[0].prompt='Kullanıcının kendi düzeltmesi';w.drafts[0].status='approved';
 w.drafts[0].editorialReview={checks:[],note:'Korunacak kullanıcı notu',reviewedAt:'2026-10-14T00:00:00.000Z',contentSnapshot:'human'};
 w.drafts[1].archived=true;w.drafts.pop();bank.selectedId=id;
 const before=structuredClone(bank),after=installAuthoredWorkspace(bank,spec.id,buildAuthoredPackage(spec));
 assert.deepEqual(after,before);assert.deepEqual(bank,before);
});
test('independent municipal stock, threshold, village personnel and council quorum checks',()=>{
 answer('local-finance','quiz',4,360*1.5);answer('local-finance','quiz',5,360*.1);
 answer('local-finance','quiz',6,`${360*1.5-430} milyon TL`);
 answer('village-union','quiz',9,80*.1);
 const majority=n=>Math.floor(n/2)+1,quarter=n=>Math.ceil(n/4);
 answer('council','quiz',4,majority(21));
 answer('council','quiz',5,Math.max(majority(13),quarter(21)));
 answer('council','quiz',7,Math.max(majority(7),quarter(21)));
 answer('council','quiz',8,Math.max(majority(12),quarter(20)));
 answer('council','quiz',6,5);answer('council','quiz',9,'İl belediyesi olduğu için 7 kişidir.');
});
test('independent proportional tax/import model: equilibrium, spending and lump-sum tax effects',()=>{
 const c=.75,t=.2,m=.1,A=40+70+90+80,slope=c*(1-t)-m,k=1/(1-slope);
 const near=(a,b)=>assert.ok(Math.abs(a-b)<1e-9);
 near(A/(1-slope),560);near(k,2);near(-c*k*20,-30);near((1-c)*k*20,10);
 answer('macro-model','quiz',5,560);answer('macro-model','quiz',6,2);
 answer('macro-model','quiz',7,'−30');answer('macro-model','quiz',8,10);
 assert.ok(1/(1-c*(1-t)+.2)<k);
});
test('independent same-period exact real return differs from approximation and expectation',()=>{
 const real=(i,p)=>(1+i)/(1+p)-1,near=(a,b)=>assert.ok(Math.abs(a-b)<1e-9);
 near(real(.32,.20)*100,10);near(real(.32,.25)*100,5.6);near(real(.20,.25)*100,-4);
 answer('real-interest','quiz',4,10);answer('real-interest','quiz',5,'158.400');
 answer('real-interest','quiz',6,'132.000');answer('real-interest','quiz',7,'5,6');
 answer('real-interest','quiz',8,'−%4');near(100*1.2/1.25,96);
});
test('dated indicators keep percent-point and relative percentage distinct; hypothetical denominators stay explicit',()=>{
 assert.equal(8-10,-2);assert.equal((8-10)/10*100,-20);assert.equal(6/60*100,10);
 answer('dated-indicators','quiz',6,'−2 yüzde puan');answer('dated-indicators','quiz',7,'−%20');
 answer('dated-indicators','quiz',8,'%10');answer('dated-indicators','fillBlank',3,60-6);
 answer('dated-indicators','quiz',2,'%8,3');answer('dated-indicators','quiz',3,'%3,7');
 for(const d of ds.filter(d=>d.id.startsWith('final-20261013-dated-indicators-')))assert.ok(d.source.location.includes('58198')||d.source.location.includes('57996'));
});
test('public-law procedure and historical safeguards retain their limits',()=>{
 answer('procurement-remedies','quiz',3,5);answer('procurement-remedies','quiz',4,10);
 answer('procurement-remedies','quiz',5,10);answer('procurement-remedies','quiz',6,3);
 answer('professions','fillBlank',3,24);answer('professions','trueFalse',3,'false');
 answer('province-detail','quiz',4,'Cumhurbaşkanı onayı — kanun');
 answer('regulators','trueFalse',3,'true');answer('lausanne','trueFalse',2,'false');
});

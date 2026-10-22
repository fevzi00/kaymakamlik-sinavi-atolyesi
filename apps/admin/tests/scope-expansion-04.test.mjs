import test from 'node:test';
import assert from 'node:assert/strict';
import {fourthScopeSpecs} from '../src/content/scope-expansion-04/index.ts';
import {buildAuthoredPackage} from '../src/content/authoredPackage.ts';
import {installMissingPrepared} from '../src/content/preparedCatalog.ts';
import {emptyWorkspace} from '../src/editorial.ts';
import {migrateWorkspace} from '../src/library/library.ts';
import {reviewItems,reviewBlockers,relevantEvidence} from '../src/review.ts';

const workspaces=fourthScopeSpecs.map(buildAuthoredPackage),ds=workspaces.flatMap(w=>w.drafts);
test('fourth batch: 320 distinct unapproved activities, 200 classic questions and six authored modes',()=>{
 assert.equal(fourthScopeSpecs.length,8);assert.equal(ds.length,320);
 assert.equal(ds.filter(d=>d.productionMode==='quiz').length,200);
 assert.equal(new Set(ds.map(d=>d.id)).size,320);
 const norm=s=>s.normalize('NFC').toLocaleLowerCase('tr').replace(/\s+/gu,' ').trim();
 assert.equal(new Set(ds.map(d=>norm(d.prompt))).size,320);
 for(const w of workspaces){
  assert.equal(w.drafts.length,40);
  for(const mode of ['quiz','trueFalse','fillBlank','flashcard','recall','compass']){
   const group=w.drafts.filter(d=>d.productionMode===mode);
   assert.equal(group.length,mode==='quiz'?25:3);assert.equal(new Set(group.map(d=>d.difficulty)).size,3);
  }
  for(const d of w.drafts){
   assert.equal(d.status,'draft');assert.ok(!d.archived&&!d.editorialReview);
   assert.ok(relevantEvidence(w,d),d.id);assert.deepEqual(reviewBlockers(d,ds),[],d.id);
   if(d.productionMode==='fillBlank')assert.equal((d.prompt.match(/___/gu)??[]).length,1);
   if(d.options.length)assert.equal(d.options.filter(s=>s===d.answer).length,1);
  }
 }
});
test('fourth batch checks every catalog peer without treating technical success as editorial approval',()=>{
 const peers=reviewItems(installMissingPrepared(migrateWorkspace(emptyWorkspace()))).map(i=>i.draft);
 for(const d of ds)assert.deepEqual(reviewBlockers(d,peers),[],d.id);
});
test('reinstallation keeps human edits, approval, note, archive, removed row and selection',()=>{
 const bank=installMissingPrepared(migrateWorkspace(emptyWorkspace())),id=`${fourthScopeSpecs[0].id}-workspace`,w=bank.workspaces[id];
 w.drafts[0].prompt='Kullanıcının değişikliği';w.drafts[0].status='approved';
 w.drafts[0].editorialReview={checks:[],note:'Korunacak not',reviewedAt:'2026-10-13',contentSnapshot:'human'};
 w.drafts[1].archived=true;w.drafts.pop();bank.selectedId=id;
 const before=structuredClone(bank);assert.deepEqual(installMissingPrepared(bank),before);assert.deepEqual(bank,before);
});
const byId=new Map(ds.map(d=>[d.id,d]));
const answer=(pack,mode,n,value)=>assert.equal(byId.get(`scope-20261013d-${pack}-${mode}-${n}`)?.answer,String(value));
test('independent tax equilibrium, incidence, surplus and deadweight checks',()=>{
 const p=(200+10)/(4+2),q=200-4*p,t=9,ps=(210-4*t)/6,pb=ps+t,qt=2*ps-10;
 answer('tax-welfare','quiz',4,p);answer('tax-welfare','quiz',5,q);
 answer('tax-welfare','quiz',6,pb);answer('tax-welfare','quiz',7,ps);answer('tax-welfare','quiz',8,qt);
 answer('tax-welfare','quiz',9,pb-p);answer('tax-welfare','quiz',10,p-ps);
 answer('tax-welfare','quiz',11,t*qt);answer('tax-welfare','quiz',12,t*(q-qt)/2);
 answer('tax-welfare','quiz',13,(50-pb)*qt/2);answer('tax-welfare','quiz',14,(ps-5)*qt/2);
 answer('tax-welfare','quiz',16,(p-ps)*qt);
 answer('tax-welfare','quiz',17,(50-p)*q/2+(p-5)*q/2);
 answer('tax-welfare','quiz',18,(50-pb)*qt/2+(ps-5)*qt/2+t*qt);
 assert.equal(1350-1296,54);answer('tax-welfare','quiz',19,54);
});
test('independent consumer interior, corner, complement and equal-utility budget checks',()=>{
 const m=360,px=12,py=24,format=n=>n.toLocaleString('tr',{useGrouping:false});
 answer('preferences','quiz',4,m/px);answer('preferences','quiz',5,m/py);
 answer('preferences','quiz',6,m/(2*px));answer('preferences','quiz',7,format(m/(2*py)));
 answer('preferences','quiz',8,format((m/(2*px))*(m/(2*py))));
 answer('preferences','quiz',9,format(px/py));
 assert.equal(10*px+10*py,360);assert.equal(20*px+5*py,360);assert.equal(5*px+20*py,540);
 assert.equal(10*10,20*5);assert.equal(5*20,100);
 assert.ok(2/px>1/py);answer('preferences','quiz',14,'X30/Y0');
 const x=m/(px+2*py),y=2*x;answer('preferences','quiz',16,`X${x}/Y${y}`);
 answer('preferences','quiz',18,`${format(540/(2*px))} / ${format(540/(2*py))}`);
 answer('preferences','quiz',19,`X${format(m/(2*(2*px)))}/Y${format(m/(2*(2*py)))}`);
});
test('old special-data regime, one-condition detention and blanket member bans remain false',()=>{
 answer('privacy-reform','trueFalse',2,'false');answer('media','trueFalse',2,'false');
 answer('party','trueFalse',2,'false');answer('integrity','quiz',9,30+15);
 answer('integrity','fillBlank',3,30+15);
});

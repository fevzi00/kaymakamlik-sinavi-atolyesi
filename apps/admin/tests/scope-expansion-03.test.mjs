import test from 'node:test';
import assert from 'node:assert/strict';
import {thirdScopeSpecs} from '../src/content/scope-expansion-03/index.ts';
import {buildAuthoredPackage} from '../src/content/authoredPackage.ts';
import {installMissingPrepared} from '../src/content/preparedCatalog.ts';
import {emptyWorkspace} from '../src/editorial.ts';
import {migrateWorkspace} from '../src/library/library.ts';
import {reviewItems,reviewBlockers,relevantEvidence} from '../src/review.ts';

const ws=thirdScopeSpecs.map(buildAuthoredPackage),drafts=ws.flatMap(w=>w.drafts);
const norm=s=>s.normalize('NFC').toLocaleLowerCase('tr').replace(/\s+/gu,' ').trim();
test('third batch: 24 original first-slice packs, 600 unapproved activities, eight courses',()=>{
 assert.equal(thirdScopeSpecs.length,24);assert.equal(drafts.length,600);
 assert.equal(new Set(ws.map(w=>w.course)).size,8);
 assert.equal(new Set(drafts.map(d=>d.id)).size,600);
 assert.equal(new Set(drafts.map(d=>norm(d.prompt))).size,600);
 for(const w of ws){
  assert.equal(w.drafts.length,25);
  for(const mode of ['quiz','trueFalse','fillBlank','flashcard','recall','compass']){
   const ds=w.drafts.filter(d=>d.productionMode===mode);
   assert.equal(ds.length,mode==='quiz'?10:3,w.topic);
   assert.equal(new Set(ds.map(d=>d.difficulty)).size,3);
  }
  for(const d of w.drafts){
   assert.equal(d.status,'draft');assert.ok(!d.archived);assert.ok(!d.editorialReview);
   assert.ok(d.sourceReference);assert.ok(d.learningObjective);assert.ok(d.explanation);
   assert.ok(relevantEvidence(w,d),d.id);
   assert.deepEqual(reviewBlockers(d,drafts),[],d.id);
   if(d.options.length)assert.equal(d.options.filter(o=>o===d.answer).length,1);
   if(d.productionMode==='fillBlank')assert.equal((d.prompt.match(/___/gu)??[]).length,1);
  }
 }
});
test('third batch technical checks include every prepared peer; this is not semantic approval',()=>{
 const all=reviewItems(installMissingPrepared(migrateWorkspace(emptyWorkspace()))).map(i=>i.draft);
 for(const d of all.filter(d=>d.id.startsWith('scope-20261013c-')))assert.deepEqual(reviewBlockers(d,all),[],d.id);
});
test('third batch reinstallation preserves edited approvals, notes, archives, removed questions and selection',()=>{
 const bank=installMissingPrepared(migrateWorkspace(emptyWorkspace())),id=`${thirdScopeSpecs[0].id}-workspace`;
 const w=bank.workspaces[id];w.drafts[0].prompt='Kullanıcının değiştirdiği soru';w.drafts[0].status='approved';
 w.drafts[0].editorialReview={checks:[],note:'Dokunma',reviewedAt:'2026-10-13',contentSnapshot:'human'};
 w.drafts[1].archived=true;w.drafts.pop();bank.selectedId=id;
 const before=structuredClone(bank);assert.deepEqual(installMissingPrepared(bank),before);assert.deepEqual(bank,before);
});
const byId=new Map(drafts.map(d=>[d.id,d]));
function answer(pack,mode,n,expected,needles=[]){
 const d=byId.get(`scope-20261013c-${pack}-${mode}-${n}`);assert.ok(d);
 assert.equal(d.answer,String(expected),d.id);
 for(const s of needles)assert.ok(d.prompt.includes(s),`${d.id}: ${s}`);
}
test('independent model arithmetic: competition, monopoly and fiscal multiplier',()=>{
 assert.equal(900-700-400,-200);assert.equal(-400,-400);answer('competition','quiz',4,'Üretmek: 200 zarar',['900','700','400']);
 answer('competition','quiz',5,(18-14)*50);answer('competition','quiz',7,25-17);
 answer('competition','fillBlank',2,(16-11)*30);
 answer('imperfect','quiz',4,(90-30)/4);answer('imperfect','quiz',5,90-2*15);
 answer('imperfect','fillBlank',2,80-20);
 const multiplier=c=>1/(1-c);
 answer('macro','quiz',4,Math.round((20+10+10)*multiplier(.8)),['20','0,8','10']);
 answer('macro','quiz',5,multiplier(.75));answer('macro','quiz',6,multiplier(.75)*15);
 answer('macro','trueFalse',2,'true');assert.equal(multiplier(.6),2.5);
 answer('macro','fillBlank',2,multiplier(.5));answer('macro','fillBlank',3,5*8);
});
test('independent upper-bound arithmetic: KVKK and residual administrative periods',()=>{
 answer('data-protection','quiz',8,`${Math.min(45+30,60)}. gün`,['45']);
 answer('data-protection','quiz',10,`${Math.min(10+30,60)}. gün`,['10']);
 answer('data-protection','compass',3,`Başvurunun ${Math.min(35+30,60)}. gününü`,['35']);
 answer('procedure','quiz',8,60-18);answer('procedure','fillBlank',3,60-24);
 answer('procedure','compass',3,`Kalan ${60-25} günü esas alırsın`);
});
test('independent hypothetical sector calculations and constitutional numeric rules',()=>{
 answer('sectors','quiz',1,900-550);answer('sectors','quiz',4,(20/40).toLocaleString('tr'));
 answer('sectors','quiz',5,30/15);answer('sectors','quiz',6,String(240-300).replace('-','−'));
 answer('sectors','quiz',7,`${1000*.2}’den ${1500*.18}’e artmıştır`);
 answer('sectors','quiz',8,(24/12)/(36/36));answer('sectors','fillBlank',1,800-500);
 answer('sectors','fillBlank',2,(18/30).toLocaleString('tr'));answer('sectors','fillBlank',3,String(180-220).replace('-','−'));
 answer('personnel','quiz',1,20);answer('personnel','quiz',8,30);
});

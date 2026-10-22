import test from 'node:test';
import assert from 'node:assert/strict';
import {secondScopeSpecs} from '../src/content/scope-expansion-02/index.ts';
import {preparedSourceSpecs} from '../src/content/sourceCatalog.ts';
import {buildAuthoredPackage} from '../src/content/authoredPackage.ts';
import {installMissingPrepared,preparedCatalog,preparedTotal} from '../src/content/preparedCatalog.ts';
import {emptyWorkspace} from '../src/editorial.ts';
import {migrateWorkspace} from '../src/library/library.ts';
import {reviewItems,reviewBlockers,relevantEvidence} from '../src/review.ts';

const normalize=s=>s.normalize('NFC').toLocaleLowerCase('tr').replace(/\s+/gu,' ').trim();
test('second scope batch: eight static sourced packs, 384 drafts, six modes and three levels',()=>{
 assert.equal(secondScopeSpecs.length,8);
 assert.equal(preparedSourceSpecs.length,67);
 assert.equal(preparedCatalog.length,87);assert.equal(preparedTotal,3374);
 const workspaces=secondScopeSpecs.map(buildAuthoredPackage),all=workspaces.flatMap(w=>w.drafts);
 assert.equal(all.length,384);
 assert.equal(new Set(all.map(d=>d.id)).size,384);
 assert.equal(new Set(all.map(d=>normalize(d.prompt))).size,384);
 for(const w of workspaces){
  assert.equal(w.drafts.length,48);
  for(const mode of ['quiz','trueFalse','fillBlank','flashcard','recall','compass']){
   const ds=w.drafts.filter(d=>d.productionMode===mode);
   assert.equal(ds.length,mode==='quiz'?18:6);
   assert.equal(new Set(ds.map(d=>d.difficulty)).size,3);
   if(mode==='quiz'||mode==='compass'){
    const positions=Array.from({length:5},(_,n)=>ds.filter(d=>d.options.indexOf(d.answer)===n).length);
    assert.ok(Math.max(...positions)-Math.min(...positions)<=1);
   }
  }
  for(const d of w.drafts){
   assert.equal(d.status,'draft');assert.ok(!d.archived);assert.ok(!d.editorialReview);
   assert.equal(d.source.checkedAt,'2026-10-13');assert.match(d.source.location,/^https:\/\//u);
   assert.ok(d.sourceReference);assert.ok(d.learningObjective);assert.ok(d.explanation);
   assert.ok(relevantEvidence(w,d),d.id);assert.deepEqual(reviewBlockers(d,all),[],d.id);
   if(d.options.length)assert.equal(d.options.filter(o=>o===d.answer).length,1);
   if(d.productionMode==='fillBlank')assert.equal((d.prompt.match(/___/gu)??[]).length,1);
  }
 }
});
test('second batch has no exact duplicate roots or technical blockers across entire catalog',()=>{
 const all=reviewItems(installMissingPrepared(migrateWorkspace(emptyWorkspace()))).map(i=>i.draft);
 for(const d of all.filter(d=>d.id.startsWith('scope-20261013b-')))assert.deepEqual(reviewBlockers(d,all),[],d.id);
});
test('additive installation preserves selection, edited approvals, archives, notes and removed rows',()=>{
 let bank=installMissingPrepared(migrateWorkspace(emptyWorkspace()));
 const id=`${secondScopeSpecs[0].id}-workspace`;
 const w=bank.workspaces[id];
 w.drafts[0].prompt='Editörün düzelttiği soru';w.drafts[0].status='approved';
 w.drafts[0].editorialReview={checks:[],note:'Kullanıcının notu',reviewedAt:'2026-10-13',contentSnapshot:'user'};
 w.drafts[1].archived=true;w.drafts.pop();bank.selectedId=id;
 const before=structuredClone(bank),after=installMissingPrepared(bank);
 assert.deepEqual(after,before);assert.deepEqual(bank,before);
});

const byId=new Map(secondScopeSpecs.map(buildAuthoredPackage).flatMap(w=>w.drafts).map(d=>[d.id,d]));
const check=(pack,mode,n,expected,needles=[])=>{
 const d=byId.get(`scope-20261013b-${pack}-${mode}-${n}`);
 const formatted=typeof expected==='number'?expected.toLocaleString('tr',{useGrouping:false,maximumFractionDigits:8}):String(expected);
 assert.ok(d);assert.equal(d.answer,formatted,d.id);
 for(const needle of needles)assert.ok(d.prompt.includes(needle),`${d.id}: ${needle}`);
};
test('independent arithmetic checks for elasticity and revenue examples',()=>{
 check('elasticity','quiz',5,25/10,['%10','%25']);
 check('elasticity','quiz',6,Math.abs(((270-300)/300)/((88-80)/80)),['80','88','300','270']);
 check('elasticity','quiz',7,'−0,2',['%25','%5']);assert.equal(-5/25,-0.2);
 check('elasticity','quiz',8,'0,4',['%15','%6']);assert.equal(6/15,0.4);
 check('elasticity','quiz',9,'−0,4 — tamamlayıcı');assert.equal(-8/20,-0.4);
 check('elasticity','quiz',10,(40*250).toLocaleString('tr'),['40','250']);
 const arc=(p0,p1,q0,q1)=>Math.abs(((q1-q0)/((q0+q1)/2))/((p1-p0)/((p0+p1)/2)));
 check('elasticity','quiz',11,arc(50,75,150,100));check('elasticity','quiz',12,arc(24,30,300,240));
 check('elasticity','quiz',13,`${(100*200).toLocaleString('tr')}’den ${(110*180).toLocaleString('tr')}’e düşer`);
 check('elasticity','quiz',14,`${(50*140-60*100).toLocaleString('tr')} artış`);
 check('elasticity','fillBlank',3,(6/12).toLocaleString('tr'));
 check('elasticity','fillBlank',4,(4/8).toLocaleString('tr'));
 check('elasticity','fillBlank',6,(30*400).toLocaleString('tr'));
});
test('independent arithmetic checks for consumer budget and utility examples',()=>{
 check('consumer','quiz',5,360/30);check('consumer','quiz',6,'−1,5');assert.equal(-30/20,-1.5);
 check('consumer','quiz',7,'6 X ve 4 Y');assert.equal(6*20+4*30,240);
 for(const [x,y] of [[8,4],[6,5],[9,3],[3,7]])assert.ok(x*20+y*30>240);
 check('consumer','quiz',8,48-36);check('consumer','quiz',9,24/6);
 check('consumer','quiz',13,'L sepeti');assert.ok(100<=100&&42>35&&120>100);
 check('consumer','quiz',14,'−2');assert.equal(34-36,-2);
 check('consumer','quiz',16,'135 — bütçe içinde');assert.equal(4*15+3*25,135);
 check('consumer','fillBlank',2,300/25);check('consumer','fillBlank',3,35-27);
 check('consumer','fillBlank',4,45/15);check('consumer','fillBlank',6,'−2');assert.equal(-8/4,-2);
});
test('independent arithmetic checks for reserve and deposit examples',()=>{
 check('money','quiz',7,1200*0.08);check('money','quiz',8,2500*(0.06-0.04));
 check('money','quiz',15,(5000+3000-1200+1200).toLocaleString('tr'));
 check('money','quiz',18,(100000+30000-25000+25000).toLocaleString('tr'));
 check('money','fillBlank',3,900*0.12);
});
test('independent arithmetic and definition checks for income and poverty examples',()=>{
 check('poverty','quiz',5,45/9);check('poverty','quiz',6,30/3);
 check('poverty','quiz',7,(1+0.5+0.3+0.3).toLocaleString('tr'));
 check('poverty','quiz',8,(84000/2.1).toLocaleString('tr'));
 check('poverty','quiz',9,(30000*0.6).toLocaleString('tr'));
 const incomes=[12000,17000,18000,21000];check('poverty','quiz',10,`%${100*incomes.filter(n=>n<18000).length/incomes.length}`);
 assert.equal(45000/1.5,30000);assert.equal(54000/1.8,30000);check('poverty','quiz',12,'İkisi de 30.000’dir');
 check('poverty','quiz',16,[8,12,20,28,52][2]);check('poverty','fillBlank',2,40/8);
 check('poverty','fillBlank',4,(24000*0.5).toLocaleString('tr'));
 // Required final year AND at least two previous years: not any three years.
 const continuous=years=>years[3]&&years.slice(0,3).filter(Boolean).length>=2;
 assert.equal(continuous([true,true,false,true]),true);
 assert.equal(continuous([true,false,false,true]),false);
 assert.equal(continuous([true,true,true,false]),false);
 check('poverty','trueFalse',5,'true');check('poverty','fillBlank',5,'iki');
});

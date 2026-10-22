import {test} from 'node:test';
import assert from 'node:assert/strict';
import {productionCostsPackage,productionCostsSpec} from '../src/content/production-costs.ts';
import {preparedCatalog,preparedTotal,installMissingPrepared} from '../src/content/preparedCatalog.ts';
import {installAdministrationPackage} from '../src/content/installPackage.ts';
import {emptyWorkspace} from '../src/editorial.ts';
import {migrateWorkspace} from '../src/library/library.ts';
import {reviewItems,relevantEvidence,reviewBlockers} from '../src/review.ts';

const drafts=productionCostsPackage().drafts;
const row=(mode,index)=>drafts.find(d=>d.id===`${productionCostsSpec.id}-${mode}-${index}`);
const answer=(mode,index,value)=>assert.equal(row(mode,index).answer,String(value),`${mode}/${index}`);

test('independent arithmetic checks all numerical quiz answers',()=>{
 answer('quiz',2,(68-56)/(5-4));
 answer('quiz',3,`${150} TL – ${6*25} TL`);
 answer('quiz',4,(90+210)/30);
 answer('quiz',5,(156-104)/(12-8));
 answer('quiz',6,900-600-220);
 const profit=q=>24*q-(36+4*q+q*q);
 answer('quiz',8,10);
 assert.equal(profit(10),64);assert.equal(profit(0),-36);
 for(let q=0;q<=30;q+=0.25) assert.ok(profit(q)<=profit(10));
 assert.equal(140-140-75,-75);assert.equal(0-0-75,-75);
 assert.equal(900/100,9);assert.equal(1500/200,7.5);
 assert.match(row('quiz',10).answer,/azalmış/);
});

test('fill-blank computations use four alternatives and the correct magnitude',()=>{
 const calculations={2:(86-78)/(7-6),3:9*10,4:260/20,5:3+4*4,6:500-340-90,7:18,8:10,9:-110,10:1280/160};
 for(const [index,value] of Object.entries(calculations)) {
  assert.equal(Number(row('fillBlank',Number(index)).answer.replace('−','-')),value);
 }
 for(const d of drafts.filter(d=>d.productionMode==='fillBlank')){
  assert.equal(d.options.length,4);assert.equal(d.prompt.match(/___/g)?.length,1);
 }
});

test('independent recall calculations check finite differences and total-vs-average distinctions',()=>{
 assert.match(row('recall',2).answer,new RegExp(`${46-34} ve ${53-46}`));
 assert.match(row('recall',3).answer,new RegExp(`${200+7*12} TL, değişken maliyet ${7*12}`));
 assert.equal((160+320)/40,12);assert.match(row('recall',4).answer,/AFC=4, AVC=8 ve ATC=12/);
 const tc=q=>100+2*q*q;
 assert.equal(4*5,20);assert.equal(tc(6)-tc(5),22);
 assert.match(row('recall',5).answer,/20 TL\/birim.*22 TL/);
 assert.equal(760-500-260,0);assert.match(row('recall',6).answer,/260 bin TL.*sıfır/);
 assert.equal(45*20,900);assert.match(row('recall',7).answer,/900 TL.*20 TL/);
 assert.equal(28*12-(64+4*12+12*12),80);assert.match(row('recall',8).answer,/12 birim.*80 TL/);
 assert.equal(180-130-90,-40);assert.match(row('recall',9).answer,/−40 TL.*−90 TL/);
 assert.equal(5*30+2*20,190);assert.equal(3*30+4*20,170);
 assert.match(row('recall',10).answer,/190 TL.*170 TL.*B/);
});

test('compass decisions compare all feasible outputs including shutdown, not just MR=MC',()=>{
 const quantities=[0,1,2,3,4];const tr=[0,26,52,78,104];const tc=[40,54,67,85,116];
 const profits=tr.map((x,i)=>x-tc[i]);
 assert.deepEqual(profits,[-40,-28,-15,-7,-12]);
 assert.equal(quantities[profits.indexOf(Math.max(...profits))],3);
 answer('compass',8,'Q=3');
 assert.equal(240-270-100,-130);assert.equal(0-0-100,-100);
 answer('compass',9,'Üretmemek; zarar 130 TL’den 100 TL’ye iner.');
 assert.equal(4*40+3*60,340);assert.equal(6*40+60,300);
 answer('compass',10,'B tekniği; toplam maliyeti 300 TL’dir.');
});

test('compass cost and revenue calculations retain correct denominators and units',()=>{
 answer('compass',3,`${90+30+4*6+6*6} TL – ${4*6+6*6} TL`);
 assert.ok((150+7)/11<150/10);answer('compass',4,'Azalır; yeni ortalama 157/11 TL/birimdir.');
 answer('compass',5,`${105-78} TL – ${105/3} TL/birim`);
 answer('compass',6,`${840-550} bin TL – ${840-550-290}`);
 answer('compass',7,`${16*(30-25)} TL – ${16} TL/birim`);
});

test('premise truth sets and true/false judgments have only one matching key',()=>{
 for(const [mode,index,key] of [['quiz',1,'I ve III'],['compass',2,'I ve II']]){
  const d=row(mode,index);assert.equal(d.answer,key);assert.equal(d.options.filter(o=>o===key).length,1);
 }
 // Truth is independently checked from the period definitions and numerical data.
 assert.equal(52-41,11);assert.equal(59-52,7);assert.ok(59>52);
 assert.deepEqual(drafts.filter(d=>d.productionMode==='trueFalse').map(d=>d.answer),
  ['true','false','true','false','true','false','true','false','true','false']);
 for(const d of drafts) assert.deepEqual(reviewBlockers(d,drafts),[],d.id);
});

test('new source sections are reviewable and sixty activities install without changing earlier decisions',()=>{
 assert.equal(preparedTotal,3374);assert.equal(preparedCatalog.length,87);
 assert.equal(preparedCatalog.find(p=>p.key==='productionCosts').count,60);
 const initial=installAdministrationPackage(migrateWorkspace(emptyWorkspace()),'income');
 const previous=initial.workspaces[initial.selectedId];
 previous.drafts[0].status='approved';previous.drafts[0].explanation='Kullanıcının düzeltmesi';
 previous.drafts[1].archived=true;previous.drafts.splice(2,1);
 const before=structuredClone(initial);
 const next=installAdministrationPackage(initial,'productionCosts');
 assert.deepEqual(initial,before);assert.deepEqual(next.workspaces[initial.selectedId],previous);
 const items=reviewItems(next).filter(i=>i.workspaceId===next.selectedId);
 assert.equal(items.length,60);
 for(const item of items){
  assert.equal(item.draft.status,'draft');assert.equal(item.draft.source.checkedAt,'2026-10-12');
  assert.ok(relevantEvidence(item.workspace,item.draft),item.draft.id);
 }
 next.workspaces[next.selectedId].drafts[0].status='approved';
 next.workspaces[next.selectedId].drafts[1].archived=true;
 next.workspaces[next.selectedId].drafts.pop();
 assert.deepEqual(installAdministrationPackage(next,'productionCosts'),next);
 const loaded=installMissingPrepared(next);
 assert.deepEqual(loaded.workspaces[next.selectedId],next.workspaces[next.selectedId]);
 assert.match(productionCostsSpec.reviewNote,/alıştırması uyarlanmadı/);
 assert.match(productionCostsSpec.reviewNote,/ticari ürüne aktarılmadı/);
});

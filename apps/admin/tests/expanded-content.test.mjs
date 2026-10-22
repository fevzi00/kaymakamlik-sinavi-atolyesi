import { test } from 'node:test';
import assert from 'node:assert/strict';
import { administrativeFoundationsPackage, foundationsSpec } from '../src/content/administrative-foundations.ts';
import { legislaturePackage, legislatureSpec } from '../src/content/legislature.ts';
import { municipalOversightPackage, oversightSpec } from '../src/content/municipal-oversight.ts';
import { executivePackage, executiveSpec } from '../src/content/executive.ts';
import { judiciaryPackage, judiciarySpec } from '../src/content/judiciary.ts';
import { specialProvincePackage, specialProvinceSpec } from '../src/content/special-provincial-administration.ts';
import { economicsPackage, economicsSpec } from '../src/content/economics-foundations.ts';
import { historyPackage, historySpec } from '../src/content/national-struggle.ts';
import { populationPackage, populationSpec } from '../src/content/population-indicators.ts';
import { tradePackage, tradeSpec } from '../src/content/trade-exchange.ts';
import { historyStatePackage, historyStateSpec } from '../src/content/national-struggle-state.ts';
import { migrationLaborPackage, migrationLaborSpec } from '../src/content/migration-labor.ts';
import { incomePackage, incomeSpec } from '../src/content/national-income.ts';
import { westernPackage, westernSpec } from '../src/content/western-front.ts';
import { urbanPackage, urbanSpec } from '../src/content/urban-development.ts';
import { productionCostsPackage, productionCostsSpec } from '../src/content/production-costs.ts';
import { constitutionProduction } from '../src/content/constitution.ts';
import { fundamentalRightsPackage } from '../src/content/fundamental-rights.ts';
import { provincialAdministrationPackage } from '../src/content/provincial-administration.ts';
import { municipalAdministrationPackage } from '../src/content/municipal-administration.ts';
import { installAdministrationPackage } from '../src/content/installPackage.ts';
import { migrateWorkspace, validateLibrary } from '../src/library/library.ts';
import { emptyWorkspace, parseBackup } from '../src/editorial.ts';
import { productionModes } from '../src/productionTypes.ts';
import { productionCoverage, productionWarnings, normalizePrompt } from '../src/production.ts';
import { examStyleWarnings } from '../src/examWriting.ts';

const packs = [
 { key:'foundations', build:administrativeFoundationsPackage, spec:foundationsSpec },
 { key:'legislature', build:legislaturePackage, spec:legislatureSpec },
 { key:'oversight', build:municipalOversightPackage, spec:oversightSpec },
 { key:'executive', build:executivePackage, spec:executiveSpec },
 { key:'judiciary', build:judiciaryPackage, spec:judiciarySpec },
 { key:'specialProvince', build:specialProvincePackage, spec:specialProvinceSpec },
 { key:'economics', build:economicsPackage, spec:economicsSpec },
 { key:'history', build:historyPackage, spec:historySpec },
 { key:'population', build:populationPackage, spec:populationSpec },
 { key:'trade', build:tradePackage, spec:tradeSpec },
 { key:'historyState', build:historyStatePackage, spec:historyStateSpec },
 { key:'migrationLabor', build:migrationLaborPackage, spec:migrationLaborSpec },
 { key:'income', build:incomePackage, spec:incomeSpec },
 { key:'western', build:westernPackage, spec:westernSpec },
 { key:'urban', build:urbanPackage, spec:urbanSpec },
 { key:'productionCosts', build:productionCostsPackage, spec:productionCostsSpec },
];
for (const p of packs) {
 test(`${p.key}: sixty draft activities, ten per mode, all references resolve`, () => {
  const w = p.build();
  assert.equal(w.drafts.length,60);
  assert.equal(new Set(w.drafts.map(d=>d.id)).size,60);
  for(const mode of Object.keys(productionModes)) assert.equal(w.drafts.filter(d=>d.productionMode===mode).length,10);
  for(const d of w.drafts) {
   assert.equal(d.status,'draft');
   assert.deepEqual(productionWarnings(d),[],d.id);
   assert.deepEqual(examStyleWarnings(d),[],d.id);
   const evidence = Object.values(p.spec.sections).find(s=>s.reference===d.sourceReference);
   assert.ok(evidence,d.id);
   assert.equal(d.learningObjective,evidence.objective);
   assert.ok(w.source.text.includes(evidence.text));
   assert.ok(d.source.location.includes(d.sourceReference));
   assert.ok(d.source.location.startsWith(evidence.url ?? p.spec.url));
   assert.equal(d.source.checkedAt,p.spec.checkedAt);
   if(d.kind==='single_choice'||d.kind==='fill_blank') {
    assert.equal(d.options.length,d.kind==='single_choice'?5:4);
    assert.equal(d.options.filter(x=>x===d.answer).length,1);
    assert.equal(new Set(d.options.map(normalizePrompt)).size,d.options.length);
   }
  }
  assert.deepEqual(parseBackup(JSON.stringify(w)),w);
  assert.deepEqual(p.build(),w);
 });
 test(`${p.key}: bounded targets and balanced A-E keys, no approved or published claims`, () => {
  const w=p.build(); const coverage=productionCoverage(w);
  assert.equal(coverage.reduce((n,r)=>n+r.target,0),60);
  assert.ok(coverage.every(r=>r.approved===0 && r.ready===0 && r.toProduce===0));
  for(const mode of ['quiz','compass']) {
   const d=w.drafts.filter(d=>d.productionMode===mode);
   for(let i=0;i<5;i++) assert.equal(d.filter(q=>q.options.indexOf(q.answer)===i).length,2);
  }
  assert.match(w.summary,/incelemesi bekler/);
 });
 test(`${p.key}: additive install preserves old content and editor changes on reopen`, () => {
  const old=installAdministrationPackage(migrateWorkspace(emptyWorkspace()),'municipal');
  const before=structuredClone(old); const l=installAdministrationPackage(old,p.key);
  assert.deepEqual(old,before);
  for(const id of Object.keys(old.workspaces)) assert.deepEqual(l.workspaces[id],old.workspaces[id]);
  assert.equal(l.selectedId,`${p.spec.id}-workspace`);
  const w=l.workspaces[l.selectedId];
  w.drafts[0].prompt='Editörün yeni metni'; w.drafts[0].status='approved';
  w.drafts[1].archived=true; w.drafts.splice(2,1);
  assert.deepEqual(installAdministrationPackage(l,p.key),l);
  assert.deepEqual(validateLibrary(JSON.parse(JSON.stringify(l))),l);
 });
}
test('1182 authored activities have unique IDs and stems; forty alternative revisions are excluded', () => {
 const all=[constitutionProduction(),fundamentalRightsPackage(),provincialAdministrationPackage(),municipalAdministrationPackage(),...packs.map(p=>p.build())].flatMap(w=>w.drafts);
 assert.equal(all.length,1182);
 assert.equal(new Set(all.map(d=>d.id)).size,1182);
 const groups=Map.groupBy(all,d=>normalizePrompt(d.prompt));
 const dup=[...groups.values()].filter(g=>g.length>1).map(g=>g.map(d=>d.id));
 assert.deepEqual(dup,[],'exact duplicate stems; semantic review is separate');
 for(const mode of Object.keys(productionModes)) assert.equal(all.filter(d=>d.productionMode===mode).length,197);
});

test('new batches retain special deadlines, denominators and the ordinary-decree scope', () => {
 const ex=executivePackage().drafts;
 assert.equal(ex.find(d=>d.id.endsWith('quiz-4')).answer,'Kırk beş gün');
 assert.match(ex.find(d=>d.id.endsWith('compass-6')).answer,new RegExp(String(600*2/3)));
 assert.match(ex.find(d=>d.id.endsWith('compass-7')).answer,/TBMM/);
 assert.match(ex.find(d=>d.id.endsWith('compass-9')).answer,/kendiliğinden yürürlükten kalkar/);
 assert.match(ex.find(d=>d.id.endsWith('quiz-3')).prompt,/Olağan/);
 const judge=judiciaryPackage().drafts;
 assert.equal(judge.find(d=>d.id.endsWith('compass-8')).answer,String(12*2/3));
 assert.match(judge.find(d=>d.id.endsWith('compass-6')).answer,/on günlük özel/);
 assert.match(judge.find(d=>d.id.endsWith('recall-9')).answer,/on yıl/);
 const local=specialProvincePackage().drafts;
 assert.equal(local.find(d=>d.id.endsWith('compass-7')).answer,String(40*3/4));
 assert.match(local.find(d=>d.id.endsWith('compass-1')).answer,/genel meclis/);
 assert.match(local.find(d=>d.id.endsWith('trueFalse-9')).answer,/true/);
});
test('new scope includes source-based numerical examples with explicit denominators', () => {
 const law=legislaturePackage().drafts;
 assert.equal(law.find(d=>d.id.endsWith('fillBlank-8')).answer,String(600*3/5));
 assert.match(law.find(d=>d.id.endsWith('compass-8')).answer,/360/);
 assert.match(law.find(d=>d.id.endsWith('compass-9')).prompt,new RegExp(String(Math.floor(600/2)+1)));
 assert.equal(30/600,0.05);
 const local=municipalOversightPackage().drafts;
 assert.match(local.find(d=>d.id.endsWith('compass-6')).answer,new RegExp(String(28*3/4)));
 assert.match(local.find(d=>d.id.endsWith('compass-7')).answer,new RegExp(String(30/3)));
 assert.match(local.find(d=>d.id.endsWith('compass-9')).answer,/iki yıllık/);
});

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { provincialAdministrationPackage, provinceSpec, provincePackageId } from '../src/content/provincial-administration.ts';
import { municipalAdministrationPackage, municipalSpec, municipalPackageId } from '../src/content/municipal-administration.ts';
import { buildAuthoredPackage } from '../src/content/authoredPackage.ts';
import { installAdministrationPackage, installRightsPackage } from '../src/content/installPackage.ts';
import { emptyWorkspace, parseBackup } from '../src/editorial.ts';
import { migrateWorkspace, validateLibrary } from '../src/library/library.ts';
import { productionModes } from '../src/productionTypes.ts';
import { productionCoverage, productionWarnings, normalizePrompt } from '../src/production.ts';
import { examStyleWarnings } from '../src/examWriting.ts';
import { constitutionProduction } from '../src/content/constitution.ts';
import { fundamentalRightsPackage } from '../src/content/fundamental-rights.ts';
import { topicSourcePlans } from '../src/content/sourceMap.ts';

const packages = [
 { key: 'province', id: provincePackageId, build: provincialAdministrationPackage, spec: provinceSpec },
 { key: 'municipal', id: municipalPackageId, build: municipalAdministrationPackage, spec: municipalSpec },
];
for (const p of packages) {
 test(`${p.key}: 36 original drafts, six per mode, explicit evidence and valid editorial fields`, () => {
  const w = p.build();
  assert.equal(w.drafts.length, 36);
  assert.equal(new Set(w.drafts.map(d => d.id)).size, 36);
  assert.equal(new Set(w.drafts.map(d => normalizePrompt(d.prompt))).size, 36);
  for (const mode of Object.keys(productionModes)) assert.equal(w.drafts.filter(d => d.productionMode === mode).length, 6);
  for (const d of w.drafts) {
   assert.equal(d.status, 'draft');
   assert.deepEqual(productionWarnings(d), [], d.id);
   assert.deepEqual(examStyleWarnings(d), [], d.id);
   const section = Object.values(p.spec.sections).find(s => s.reference === d.sourceReference);
   assert.ok(section, d.id);
   assert.equal(d.learningObjective, section.objective);
   assert.ok(w.source.text.includes(section.reference) && w.source.text.includes(section.text));
   assert.ok(d.source.location.includes(section.reference));
   assert.equal(d.source.checkedAt, '2026-10-09');
   assert.equal(new URL(p.spec.url).hostname, 'mevzuat.adalet.gov.tr');
   if (d.kind === 'single_choice' || d.kind === 'fill_blank') {
    assert.equal(d.options.length, d.kind === 'single_choice' ? 5 : 4);
    assert.equal(d.options.filter(o => o === d.answer).length, 1);
   }
   if (d.kind === 'fill_blank') assert.equal(d.prompt.match(/___/g)?.length, 1);
   if (d.kind === 'true_false') assert.ok(['true', 'false'].includes(d.answer));
  }
  assert.deepEqual(parseBackup(JSON.stringify(w)), w);
  assert.deepEqual(p.build(), w, 'stable IDs and deterministic answer order');
 });
 test(`${p.key}: per-level targets count drafts without marking them ready or adding a fixed quota`, () => {
  const rows = productionCoverage(p.build());
  assert.equal(rows.reduce((n, r) => n + r.target, 0), 36);
  assert.equal(rows.reduce((n, r) => n + r.existing, 0), 36);
  assert.ok(rows.every(r => r.ready === 0 && r.approved === 0 && r.toProduce === 0));
  for (const mode of ['quiz', 'compass']) {
   const positions = p.build().drafts.filter(d => d.productionMode === mode).map(d => d.options.indexOf(d.answer));
   assert.equal(new Set(positions).size, 5);
  }
 });
 test(`${p.key}: reopening preserves edits, approvals, archived and deleted records`, () => {
  const old = installRightsPackage(migrateWorkspace(emptyWorkspace()));
  const snapshot = structuredClone(old);
  const installed = installAdministrationPackage(old, p.key);
  assert.deepEqual(old, snapshot, 'installer must not mutate input');
  assert.equal(installed.selectedId, `${p.id}-workspace`);
  for (const id of Object.keys(old.workspaces)) assert.deepEqual(installed.workspaces[id], old.workspaces[id]);
  const w = installed.workspaces[installed.selectedId];
  w.drafts[0].prompt = 'Kullanıcının düzelttiği soru'; w.drafts[0].status = 'approved';
  w.drafts[1].archived = true; w.drafts.splice(2, 1);
  w.productionPlanReason = 'Editörün yeni kapsam kararı';
  assert.deepEqual(installAdministrationPackage(installed, p.key), installed);
  assert.deepEqual(validateLibrary(JSON.parse(JSON.stringify(installed))), installed);
 });
}
test('two new courses coexist with previous packages; 222 drafts excludes alternative revisions', () => {
 const drafts = [constitutionProduction(), fundamentalRightsPackage(), ...packages.map(p => p.build())].flatMap(w => w.drafts);
 assert.equal(drafts.length, 222);
 assert.equal(new Set(drafts.map(d => d.id)).size, 222);
 assert.equal(new Set(drafts.map(d => normalizePrompt(d.prompt))).size, 222);
 let l = installRightsPackage(migrateWorkspace(emptyWorkspace()));
 l = installAdministrationPackage(l, 'province');
 l = installAdministrationPackage(l, 'municipal');
 assert.equal(l.workspaces[`${provincePackageId}-workspace`].course, provinceSpec.course);
 assert.equal(l.workspaces[`${municipalPackageId}-workspace`].course, municipalSpec.course);
});
test('invalid source references, duplicate stems and wrong option counts fail before installation', () => {
 const unknown = structuredClone(provinceSpec); unknown.rows.quiz[0][1] = 'missing';
 assert.throws(() => buildAuthoredPackage(unknown), /Kaynak kesiti/);
 const duplicate = structuredClone(provinceSpec); duplicate.rows.quiz[1][2] = duplicate.rows.quiz[0][2];
 assert.throws(() => buildAuthoredPackage(duplicate), /yinelenen/);
 const options = structuredClone(municipalSpec); options.rows.quiz[0][5].pop();
 assert.throws(() => buildAuthoredPackage(options), /Geçersiz seçenekler/);
 const l = migrateWorkspace(emptyWorkspace()); const before = structuredClone(l);
 assert.throws(() => installAdministrationPackage(l, 'unknown'), /Bilinmeyen/);
 assert.deepEqual(l, before);
});
test('identity and same-name conflicts cannot overwrite an unrelated workspace', () => {
 for (const p of packages) {
  const l = migrateWorkspace(emptyWorkspace());
  l.nodes[0].id = `${p.id}-workspace`;
  const before = structuredClone(l);
  assert.throws(() => installAdministrationPackage(l, p.key), /kimliği/);
  assert.deepEqual(l, before);
  const duplicateName = installAdministrationPackage(migrateWorkspace(emptyWorkspace()), p.key);
  const id = `${p.id}-workspace`; const replacement = `${id}-user-copy`;
  duplicateName.nodes.find(n => n.id === id).id = replacement;
  duplicateName.workspaces[replacement] = duplicateName.workspaces[id]; delete duplicateName.workspaces[id];
  duplicateName.links[replacement] = duplicateName.links[id]; delete duplicateName.links[id];
  duplicateName.selectedId = replacement;
  const checked = validateLibrary(duplicateName); const prior = structuredClone(checked);
  assert.throws(() => installAdministrationPackage(checked, p.key), /Aynı adlı/);
  assert.deepEqual(checked, prior);
 }
});
test('municipal worked examples distinguish attendance, voting and provincial-city exception', () => {
 const d = municipalAdministrationPackage().drafts;
 const firstQuorum = Math.floor(28 / 2) + 1;
 const postponedQuorum = Math.ceil(28 / 4);
 const decisionQuorum = Math.max(Math.floor(8 / 2) + 1, Math.ceil(28 / 4));
 assert.equal(firstQuorum, 15); assert.equal(postponedQuorum, 7); assert.equal(decisionQuorum, 7);
 assert.equal(d.find(q => q.id.endsWith('compass-2')).answer, String(postponedQuorum));
 assert.match(d.find(q => q.id.endsWith('compass-3')).answer, /en az 7 kabul/);
 assert.equal(d.find(q => q.id.endsWith('compass-5')).answer, '7');
 assert.match(d.find(q => q.id.endsWith('compass-5')).prompt, /Büyükşehir belediyesi olmayan bir il belediyesi/);
});
test('roadmap readiness describes limited production scope, not full legislative verification', () => {
 for (const id of ['s01', 'l01']) {
  const topic = topicSourcePlans.find(t => t.id === id);
  assert.equal(topic.readiness, 'ready'); assert.match(topic.scope, /Yalnız paketteki seçilmiş/);
  assert.match(topic.next, /ikinci/);
 }
 assert.match(provinceSpec.reviewNote, /Atama, disiplin/);
 assert.match(municipalSpec.reviewNote, /Büyükşehirlerin özel hükümleri/);
});

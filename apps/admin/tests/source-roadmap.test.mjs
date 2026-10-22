import { test } from 'node:test';
import assert from 'node:assert/strict';
import { sourceCandidates, topicSourcePlans } from '../src/content/sourceMap.ts';
import { fundamentalRightsPackage, rightsPackageId } from '../src/content/fundamental-rights.ts';
import { installRightsPackage, installStyleRevision } from '../src/content/installPackage.ts';
import { emptyWorkspace, parseBackup, validateWorkspace } from '../src/editorial.ts';
import { migrateWorkspace } from '../src/library/library.ts';
import { productionCoverage, productionWarnings, nextBatch } from '../src/production.ts';
import { productionModes } from '../src/productionTypes.ts';
import { examStyleWarnings } from '../src/examWriting.ts';

test('roadmap covers eight courses and 24 scoped topics with valid source links', () => {
 assert.equal(topicSourcePlans.length, 24);
 assert.equal(new Set(topicSourcePlans.map(t => t.course)).size, 8);
 assert.equal(new Set(topicSourcePlans.map(t => t.id)).size, 24);
 for (const t of topicSourcePlans) {
   assert.ok(t.objectives.length && t.next && t.scope);
   for (const id of t.sources) assert.ok(sourceCandidates.some(s => s.id === id));
    if (t.readiness === 'ready') assert.ok(t.sources.length && t.sources.every(id => ['constitution', 'province', 'municipal', 'specialProvince', 'tcmb', 'market', 'firmTheory', 'msbHistory', 'atamSivas', 'battleChronology'].includes(id)));
 }
});
test('new package has 30 draft records across six modes and source metadata', () => {
 const w = fundamentalRightsPackage();
 assert.equal(w.drafts.length, 30);
 assert.equal(new Set(w.drafts.map(d => d.prompt)).size, 30);
 for (const mode of Object.keys(productionModes)) assert.equal(w.drafts.filter(d => d.productionMode === mode).length, 5);
 for (const d of w.drafts) {
   assert.equal(d.status, 'draft'); assert.deepEqual(productionWarnings(d), [], d.id);
   assert.deepEqual(examStyleWarnings(d), [], d.id);
   assert.match(d.sourceReference, /m\.(12|13|14|15|16)$/);
   if (d.kind === 'single_choice') assert.equal(d.options.length, 5);
 }
 assert.deepEqual(parseBackup(JSON.stringify(w)), w);
});
test('new topic installs alongside existing content and never resets edits', () => {
 const l = installStyleRevision(migrateWorkspace(emptyWorkspace())); const priorId = l.selectedId;
 const next = installRightsPackage(l);
 assert.equal(next.selectedId, `${rightsPackageId}-workspace`);
 assert.deepEqual(next.workspaces[priorId], l.workspaces[priorId]);
 next.workspaces[next.selectedId].drafts[0].prompt = 'Editör düzeltmesi';
 assert.deepEqual(installRightsPackage(next), next);
});
test('explicit 30-item plan does not manufacture 950-item backlog', () => {
 const w = fundamentalRightsPackage(); const rows = productionCoverage(w);
 assert.equal(rows.reduce((n, r) => n + (r.target ?? 0), 0), 30);
 assert.equal(rows.reduce((n, r) => n + (r.toProduce ?? 0), 0), 0);
 assert.equal(rows.reduce((n, r) => n + r.ready, 0), 0);
 assert.equal(nextBatch(w, 'quiz', 1), null);
});
test('old backups remain unplanned and explicit zero stays zero', () => {
 const old = emptyWorkspace(); const restored = parseBackup(JSON.stringify(old));
 assert.equal(restored.productionTargets, undefined);
 assert.ok(productionCoverage(restored).every(r => r.target === null));
 const w = { ...old, productionTargets: { quiz: [0, 3, null] }, productionPlanReason: 'Kazanım kapsamı' };
 assert.deepEqual(parseBackup(JSON.stringify(w)), w);
 assert.equal(productionCoverage(w)[0].target, 0);
 assert.equal(nextBatch(w, 'quiz', 2).count, 3);
 assert.equal(nextBatch({ ...w, productionPlanReason: '' }, 'quiz', 2), null);
});
test('bad plan backups are rejected without accepting invalid cells', () => {
 for (const targets of [null, [], { unknown: [1,2,3] }, { quiz: [1,2] }, { quiz: [-1,0,0] }, { quiz: [1.5,0,0] }, { quiz: ['2',0,0] }, { quiz: [1001,0,0] }]) {
   assert.throws(() => validateWorkspace({ ...emptyWorkspace(), productionTargets: targets }));
 }
 assert.throws(() => validateWorkspace({ ...emptyWorkspace(), productionPlanReason: 42 }));
});

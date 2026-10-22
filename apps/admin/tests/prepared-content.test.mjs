import { test } from 'node:test';
import assert from 'node:assert/strict';
import { constitutionProduction, packageId } from '../src/content/constitution.ts';
import { installConstitutionPackage } from '../src/content/installPackage.ts';
import { productionWarnings, normalizePrompt } from '../src/production.ts';
import { productionModes } from '../src/productionTypes.ts';
import { migrateWorkspace } from '../src/library/library.ts';
import { emptyWorkspace, parseBackup } from '../src/editorial.ts';

test('120 authored drafts: twenty per mode with stable unique IDs', () => {
  const w = constitutionProduction();
  assert.equal(w.drafts.length, 120);
  assert.equal(new Set(w.drafts.map(d => d.id)).size, 120);
  assert.equal(new Set(w.drafts.map(d => normalizePrompt(d.prompt))).size, 120);
  for (const mode of Object.keys(productionModes)) assert.equal(w.drafts.filter(d => d.productionMode === mode).length, 20);
  assert.deepEqual(w, constitutionProduction());
});
test('every draft has technical fields, article reference and no approval', () => {
  for (const d of constitutionProduction().drafts) {
    assert.deepEqual(productionWarnings(d), [], d.id);
    assert.equal(d.status, 'draft');
    assert.ok(d.learningObjective.length > 10);
    assert.match(d.sourceReference, /Anayasası m\.[\d, ]+$/);
    assert.equal(d.source.checkedAt, '2026-10-09');
    if (['single_choice', 'fill_blank'].includes(d.kind)) {
      assert.equal(d.options.length, 4);
      assert.equal(d.options.filter(o => o === d.answer).length, 1);
    }
  }
});
test('choice answer positions are distributed rather than always first', () => {
  for (const mode of ['quiz', 'fillBlank', 'compass']) {
    const rows = constitutionProduction().drafts.filter(d => d.productionMode === mode);
    for (const index of [0, 1, 2, 3]) assert.equal(rows.filter(d => d.options.indexOf(d.answer) === index).length, 5);
  }
});
test('source includes all eleven articles and current executive/judicial wording', () => {
  const text = constitutionProduction().source.text;
  for (let i = 1; i <= 11; i++) assert.ok(text.includes(`MADDE ${i}-`));
  assert.ok(text.includes('bağımsız ve tarafsız'));
  assert.ok(!text.includes('Bakanlar Kurulu'));
});
test('package installation preserves existing work and opens separate workspace', () => {
  const old = migrateWorkspace(emptyWorkspace());
  const snapshot = structuredClone(old);
  const next = installConstitutionPackage(old);
  assert.deepEqual(old, snapshot);
  assert.deepEqual(next.workspaces[old.selectedId], old.workspaces[old.selectedId]);
  assert.equal(next.selectedId, `${packageId}-workspace`);
  assert.equal(next.workspaces[next.selectedId].drafts.length, 120);
  assert.equal(Object.keys(next.workspaces).length, 2);
});
test('reopening preserves user edits, approvals and deletions', () => {
  const first = installConstitutionPackage(migrateWorkspace(emptyWorkspace()));
  const w = first.workspaces[first.selectedId];
  w.drafts[0].prompt = 'Editör düzeltmesi'; w.drafts[0].status = 'approved';
  w.drafts[1].archived = true; w.drafts.pop();
  const next = installConstitutionPackage(first);
  assert.deepEqual(next.workspaces[first.selectedId], w);
  assert.equal(next.nodes.length, first.nodes.length);
});
test('workspace download roundtrips all 120 records and metadata', () => {
  const w = constitutionProduction();
  assert.deepEqual(parseBackup(JSON.stringify(w)), w);
});

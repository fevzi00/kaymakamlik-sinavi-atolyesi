import { test } from 'node:test';
import assert from 'node:assert/strict';
import { emptyWorkspace, importDrafts, parseBackup, validateWorkspace } from '../src/editorial.ts';
import { batchPrompt, importBatch, nextBatch, productionCoverage, productionWarnings, targetFor } from '../src/production.ts';
const workspace = () => ({ ...emptyWorkspace(), source: { title: 'Test kaynağı', location: 'Madde 1', checkedAt: '2026-10-09', text: 'Yalnız test için kaynak.' }, productionObjectives: 'Test kazanımı', productionPlanReason: 'Test kapsamı', productionTargets: { quiz: [80, 0, null] } });
const question = (patch = {}) => ({ kind: 'single_choice', prompt: 'Test sorusu?', answer: 'A', options: ['A', 'B'], explanation: 'Test açıklaması', difficulty: 1, productionMode: 'quiz', learningObjective: 'Test kazanımı', sourceReference: 'Madde 1', ...patch });
const raw = (...questions) => JSON.stringify({ summary: 'Özet', concepts: [], questions });
const batch = { mode: 'quiz', level: 1, count: 25 };
test('targets are explicit and unplanned differs from zero', () => {
  const rows = productionCoverage(workspace());
  assert.equal(rows.length, 18);
  assert.equal(rows.reduce((n, r) => n + (r.target ?? 0), 0), 80);
  assert.equal(targetFor(workspace(), 'quiz', 2), 0);
  assert.equal(targetFor(workspace(), 'quiz', 3), null);
  assert.ok(productionCoverage(emptyWorkspace()).every(r => r.target === null && r.toProduce === null));
  assert.equal(nextBatch(emptyWorkspace(), 'quiz', 1), null);
});
test('batch import preserves metadata but never external approval', () => {
  const w = workspace();
  w.drafts = importBatch(raw(question({ status: 'approved' })), w, batch).drafts;
  assert.equal(w.drafts[0].status, 'draft');
  assert.equal(w.drafts[0].sourceReference, 'Madde 1');
  assert.deepEqual(parseBackup(JSON.stringify(w)), w);
});
test('old backups remain supported without invented production metadata', () => {
  const w = emptyWorkspace();
  assert.deepEqual(validateWorkspace(w), w);
  const q = question(); delete q.productionMode; delete q.learningObjective; delete q.sourceReference; delete q.difficulty;
  w.drafts = importDrafts(raw(q), w.source).drafts;
  assert.equal(productionCoverage(w).reduce((n, r) => n + r.existing, 0), 0);
});
test('recall and compass have separate counters, not automatic reuse counts', () => {
  const w = workspace();
  w.drafts = importDrafts(raw(question(), question({ prompt: 'Karar?', productionMode: 'compass' }), question({ prompt: 'Hatırla?', kind: 'flashcard', options: [], productionMode: 'recall' })), w.source).drafts;
  assert.equal(productionCoverage(w).reduce((n, r) => n + r.existing, 0), 3);
  assert.equal(productionCoverage(w).find(r => r.mode === 'recall' && r.level === 1).existing, 1);
});
test('repeated prompts and archives cannot inflate coverage', () => {
  const w = workspace();
  w.drafts = importDrafts(raw(question(), question({ prompt: ' TEST SORUSU? ', productionMode: 'compass' }), question({ prompt: 'Arşiv?' })), w.source).drafts.map(d => ({ ...d, status: 'approved' }));
  w.drafts[2].archived = true;
  assert.equal(productionCoverage(w).reduce((n, r) => n + r.existing, 0), 1);
  assert.equal(productionCoverage(w).reduce((n, r) => n + r.ready, 0), 0);
});
test('approved does not mean production checks passed', () => {
  const w = workspace();
  w.drafts = importDrafts(raw(question({ sourceReference: '' })), w.source).drafts.map(d => ({ ...d, status: 'approved' }));
  const row = productionCoverage(w)[0];
  assert.equal(row.approved, 1); assert.equal(row.ready, 0); assert.equal(row.toReview, 1);
});
test('rejects duplicates atomically across existing and incoming records', () => {
  const w = workspace();
  w.drafts = importBatch(raw(question()), w, batch).drafts;
  assert.throws(() => importBatch(raw(question({ prompt: 'Yeni?' }), question()), w, batch), /tekrarlıyor/);
  assert.equal(w.drafts.length, 1);
  assert.throws(() => importBatch(raw(question(), question()), workspace(), batch), /tekrarlıyor/);
});
test('rejects wrong level, wrong mode, missing reference and duplicate options', () => {
  for (const patch of [{ difficulty: 2 }, { productionMode: 'compass' }, { sourceReference: '' }, { learningObjective: '' }, { options: ['A', ' a '] }]) assert.throws(() => importBatch(raw(question(patch)), workspace(), batch));
  assert.throws(() => importBatch(raw(question(), question({ prompt: 'Başka?' })), workspace(), { ...batch, count: 1 }));
});
test('metadata validates imports and backups, including incompatible kinds', () => {
  for (const patch of [{ productionMode: 'evil' }, { productionMode: 'recall' }, { sourceReference: 42 }, { learningObjective: null }]) assert.throws(() => importDrafts(raw(question(patch)), workspace().source));
  const w = workspace(); w.drafts = importBatch(raw(question()), w, batch).drafts;
  assert.throws(() => validateWorkspace({ ...w, productionObjectives: 4 }));
  assert.throws(() => validateWorkspace({ ...w, drafts: [{ ...w.drafts[0], productionMode: 'recall' }] }));
});
test('prompt requires source and objectives, requests exact mode and level', () => {
  const w = workspace();
  assert.throws(() => batchPrompt(w, batch, ''));
  assert.throws(() => batchPrompt(emptyWorkspace(), batch, 'Kazanım'));
  assert.throws(() => batchPrompt(w, { ...batch, count: 26 }, 'Kazanım'));
  const prompt = batchPrompt(w, batch, 'Kazanım');
  for (const text of ['sourceReference', 'learningObjective', 'productionMode: "quiz"', 'difficulty: 1', w.source.text]) assert.ok(prompt.includes(text));
});
test('next batches cap at 25 and stop when pending drafts fill quota', () => {
  const w = workspace();
  assert.equal(nextBatch(w, 'quiz', 1).count, 25);
  w.drafts = importDrafts(raw(...Array.from({ length: 79 }, (_, i) => question({ prompt: `Test ${i}` }))), w.source).drafts;
  assert.equal(nextBatch(w, 'quiz', 1).count, 1);
  w.drafts.push({ ...w.drafts[0], id: 'last', prompt: 'Son test' });
  assert.equal(nextBatch(w, 'quiz', 1), null);
  assert.equal(productionCoverage(w)[0].ready, 0);
});
test('partial valid batch is accepted without fabricating extra content', () => {
  const imported = importBatch(raw(question()), workspace(), batch);
  assert.equal(imported.drafts.length, 1);
  assert.deepEqual(productionWarnings(imported.drafts[0]), []);
});

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { duplicateGroups, emptyWorkspace, importDrafts, makePrompt, packagePreview, warnings, parseBackup, validateWorkspace } from '../src/editorial.ts';
const question = { kind: 'true_false', prompt: 'Test ifadesi', answer: 'true', options: [], explanation: 'Test açıklaması', status: 'approved', id: 'external' };
const raw = questions => JSON.stringify({ summary: 'Özet', concepts: ['Kavram'], questions });
test('difficulty survives import and backup without inventing a level for old drafts', () => {
  const w = emptyWorkspace();
  w.drafts = importDrafts(raw([{ ...question, difficulty: 2 }, question]), w.source).drafts;
  assert.equal(w.drafts[0].difficulty, 2);
  assert.equal(w.drafts[1].difficulty, undefined);
  assert.deepEqual(parseBackup(JSON.stringify(w)), w);
  for (const difficulty of [0, 4, '2', null]) {
    assert.throws(() => importDrafts(raw([{ ...question, difficulty }]), w.source));
    assert.throws(() => validateWorkspace({ ...w, drafts: [{ ...w.drafts[0], difficulty }] }));
  }
});
test('choice-based blanks require editorial options and the correct answer among them', () => {
  const w = emptyWorkspace();
  const draft = importDrafts(raw([{ ...question, kind: 'fill_blank', prompt: 'Eksik ___', answer: 'A' }]), w.source).drafts[0];
  assert.ok(warnings(draft).includes('Seçenekleri ve doğru yanıtı kontrol et'));
  assert.ok(!warnings({ ...draft, options: ['A', 'B'] }).includes('Seçenekleri ve doğru yanıtı kontrol et'));
  w.source.text = 'Kaynak';
  const prompt = makePrompt(w, { single_choice: 0, true_false: 0, fill_blank: 2, flashcard: 0 });
  assert.ok(prompt.includes('difficulty'));
  assert.ok(prompt.includes('options doğru yanıtı da içersin'));
});
test('empty workspace contains no invented questions', () => assert.equal(emptyWorkspace().drafts.length, 0));
test('import always assigns fresh identities and draft status', () => {
  const w = emptyWorkspace(); const a = importDrafts(raw([question]), w.source).drafts[0];
  const b = importDrafts(raw([question]), w.source).drafts[0];
  assert.equal(a.status, 'draft'); assert.notEqual(a.id, 'external'); assert.notEqual(a.id, b.id);
});
test('invalid structures fail atomically', () => {
  assert.throws(() => importDrafts(raw([question, { ...question, kind: 'evil' }]), emptyWorkspace().source));
  assert.throws(() => importDrafts(raw([null]), emptyWorkspace().source));
  assert.throws(() => importDrafts(raw([{ ...question, options: [1] }]), emptyWorkspace().source));
});
test('missing answers are warnings, not import blockers', () => {
  const d = importDrafts(raw([{ ...question, answer: '' }]), emptyWorkspace().source).drafts[0];
  assert.ok(warnings(d).includes('Yanıt eksik'));
});
test('source attribution is captured at import time', () => {
  const w = emptyWorkspace(); w.source.title = 'Kaynak A';
  const d = importDrafts(raw([question]), w.source).drafts[0]; w.source.title = 'Kaynak B';
  assert.equal(d.source.title, 'Kaynak A');
});
test('prompt needs a source and valid counts', () => {
  const w = emptyWorkspace(); const c = { single_choice: 10, true_false: 5, fill_blank: 5, flashcard: 5 };
  assert.throws(() => makePrompt(w, c)); w.source.text = 'Seçilen kaynak';
  assert.ok(makePrompt(w, c).includes('Seçilen kaynak')); assert.throws(() => makePrompt(w, { ...c, flashcard: -1 }));
});
test('package only contains selected approved drafts and preserves warnings', () => {
  const w = emptyWorkspace(); w.drafts = importDrafts(raw([question, question]), w.source).drafts;
  assert.throws(() => packagePreview(w, [w.drafts[0].id]));
  w.drafts[0].status = 'approved'; const p = packagePreview(w, [w.drafts[0].id]);
  assert.equal(p.drafts.length, 1); assert.equal(p.counts.true_false, 1); assert.ok(p.warnings.length); assert.throws(() => packagePreview(w, []));
});
test('fenced JSON is accepted', () => assert.equal(importDrafts('```json\n' + raw([question]) + '\n```', emptyWorkspace().source).drafts.length, 1));
test('backup round trip preserves approved status and source without sharing references', () => {
  const w = emptyWorkspace(); w.drafts = importDrafts(raw([question]), w.source).drafts;
  w.drafts[0].status = 'approved';
  const restored = parseBackup(JSON.stringify(w));
  assert.deepEqual(restored, w);
  restored.drafts[0].source.title = 'Changed';
  assert.equal(w.drafts[0].source.title, '');
});
test('backup rejects unsupported versions and non-workspace JSON', () => {
  for (const bad of [null, [], {}, { ...emptyWorkspace(), schema: 2 }, { ...emptyWorkspace(), access: 'admin' }]) assert.throws(() => validateWorkspace(bad));
  assert.throws(() => parseBackup(raw([question])));
  assert.throws(() => parseBackup('{broken'));
});
test('backup rejects invalid nested fields', () => {
  const w = emptyWorkspace(); w.drafts = importDrafts(raw([question]), w.source).drafts;
  for (const patch of [{ source: null }, { options: [1] }, { kind: 'unknown' }, { status: 'published' }, { id: '' }, { answer: false }]) {
    assert.throws(() => validateWorkspace({ ...w, drafts: [{ ...w.drafts[0], ...patch }] }));
  }
  assert.throws(() => validateWorkspace({ ...w, source: { ...w.source, text: null } }));
});
test('backup rejects duplicate identities', () => {
  const w = emptyWorkspace(); w.drafts = importDrafts(raw([question]), w.source).drafts;
  w.drafts.push(structuredClone(w.drafts[0]));
  assert.throws(() => validateWorkspace(w));
});
test('backup permits editorial omissions as previously chosen', () => {
  const w = emptyWorkspace(); w.drafts = importDrafts(raw([{ ...question, answer: '', explanation: '' }]), w.source).drafts;
  w.drafts[0].status = 'approved';
  assert.equal(validateWorkspace(w).drafts[0].status, 'approved');
});
test('backup size limit is measured in UTF-8 bytes', () => {
  assert.throws(() => parseBackup(JSON.stringify({ ...emptyWorkspace(), summary: 'ğ'.repeat(11 * 1024 * 1024) })), /20 MB/);
});
test('duplicate detection normalizes Turkish case and whitespace without deleting drafts', () => {
  const w = emptyWorkspace();
  w.drafts = importDrafts(raw([{ ...question, prompt: 'İL   sınırı' }, { ...question, prompt: ' il sınırı\n' }]), w.source).drafts;
  const before = structuredClone(w.drafts);
  assert.equal(duplicateGroups(w.drafts).length, 1);
  assert.deepEqual(w.drafts, before);
});
test('duplicate text is flagged even when the answers conflict', () => {
  const drafts = importDrafts(raw([question, { ...question, answer: 'false' }]), emptyWorkspace().source).drafts;
  assert.equal(duplicateGroups(drafts)[0].ids.length, 2);
});
test('blank texts and different exercise types are not duplicate groups', () => {
  const drafts = importDrafts(raw([question, { ...question, kind: 'flashcard' }, { ...question, prompt: '' }, { ...question, prompt: ' ' }]), emptyWorkspace().source).drafts;
  assert.equal(duplicateGroups(drafts).length, 0);
});
test('reimport detects matches against existing records as well as within new batch', () => {
  const source = emptyWorkspace().source;
  const drafts = [...importDrafts(raw([question]), source).drafts, ...importDrafts(raw([question, question]), source).drafts];
  assert.equal(duplicateGroups(drafts)[0].ids.length, 3);
});
test('duplicate warnings export without blocking approved content', () => {
  const w = emptyWorkspace(); w.drafts = importDrafts(raw([question, question]), w.source).drafts;
  w.drafts.forEach(d => { d.status = 'approved'; });
  const p = packagePreview(w, [w.drafts[0].id]);
  assert.ok(p.warnings.some(warning => warning.message.includes('tekrarlanan')));
  assert.equal(p.drafts.length, 1);
});

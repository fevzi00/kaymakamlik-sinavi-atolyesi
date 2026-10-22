import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { duplicateGroups, importDrafts, warnings } from '../src/editorial.ts';
const raw = readFileSync(new URL('../../../packages/pilot_content/assets/constitution.json', import.meta.url), 'utf8');
const data = JSON.parse(raw);
const source = { title: 'AYM', location: 'm.1–11', checkedAt: '', text: '' };
test('pilot includes the agreed distribution and references all eleven articles', () => {
  assert.equal(data.questions.length, 25);
  const counts = Object.fromEntries(['single_choice', 'true_false', 'fill_blank', 'flashcard'].map(k => [k, data.questions.filter(q => q.kind === k).length]));
  assert.deepEqual(counts, { single_choice: 10, true_false: 5, fill_blank: 5, flashcard: 5 });
  assert.deepEqual([...new Set(data.questions.map(q => q.article))].sort((a,b)=>a-b), [1,2,3,4,5,6,7,8,9,10,11]);
});
test('pilot imports without auto-approval and only warns about pending source check', () => {
  const { drafts } = importDrafts(raw, source);
  for (const d of drafts) {
    assert.equal(d.status, 'draft');
    assert.deepEqual(warnings(d), ['Kontrol tarihi eksik']);
  }
  assert.equal(duplicateGroups(drafts).length, 0);
});
test('pilot multiple choice answers are unique options and blank tasks have one blank', () => {
  for (const q of data.questions) {
    assert.ok(q.explanation.includes(String(q.article)));
    if (q.kind === 'single_choice') {
      assert.equal(q.options.length, 5);
      assert.equal(new Set(q.options).size, 5);
      assert.equal(q.options.filter(o => o === q.answer).length, 1);
    }
    if (q.kind === 'fill_blank') assert.equal(q.prompt.match(/___/g).length, 1);
  }
});

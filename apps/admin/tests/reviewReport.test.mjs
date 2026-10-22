import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { matchesPilot, parseReviewReport } from '../src/pilot/reviewReport.ts';
const { questions } = JSON.parse(readFileSync(new URL('../../../packages/pilot_content/assets/constitution.json', import.meta.url), 'utf8'));
const row = { question_id: 'constitution-v1-1', kind: questions[0].kind, prompt: questions[0].prompt, article: 1, expected_answer: questions[0].answer, issues: ['Belirsiz'], note: 'Maddeyi kontrol et' };
const report = { format: 'pilot-review-v1', pilot_version: 'constitution-v1', created_at: '2026-10-08T12:00:00.000Z', source: 'https://www.anayasa.gov.tr/tr/mevzuat/anayasa/', verification: 'Bekliyor', reviews: [row] };
test('mobile report round trips without changing content', () => assert.deepEqual(parseReviewReport(JSON.stringify(report)), report));
test('all 25 mobile IDs map to their correct pilot references', () => {
  questions.forEach((q, i) => assert.equal(matchesPilot({ ...row, question_id: `constitution-v1-${i + 1}`, kind: q.kind, prompt: q.prompt, expected_answer: q.answer, article: q.article }, questions), true));
});
test('stale text answer kind or article does not match', () => {
  for (const patch of [{ prompt: 'Eski soru' }, { expected_answer: 'Eski yanıt' }, { kind: 'flashcard' }, { article: 2 }, { question_id: 'constitution-v1-25' }]) assert.equal(matchesPilot({ ...row, ...patch }, questions), false);
});
test('invalid envelopes and versions fail atomically', () => {
  for (const value of [null, [], {}, { ...report, format: 'pilot-review-v2' }, { ...report, pilot_version: 'unknown' }, { ...report, created_at: 'invalid' }, { ...report, reviews: null }]) assert.throws(() => parseReviewReport(JSON.stringify(value)));
});
test('malformed review fields and duplicate IDs are rejected', () => {
  for (const patch of [{ note: null }, { note: 'x'.repeat(2001) }, { article: 1.5 }, { question_id: 'constitution-v1-26' }, { expected_answer: false }, { issues: ['unknown'] }, { issues: ['Hatalı', 'Hatalı'] }]) assert.throws(() => parseReviewReport(JSON.stringify({ ...report, reviews: [{ ...row, ...patch }] })));
  assert.throws(() => parseReviewReport(JSON.stringify({ ...report, reviews: [row, row] })));
});
test('empty report is valid, not an approval instruction', () => assert.deepEqual(parseReviewReport(JSON.stringify({ ...report, reviews: [] })).reviews, []));
test('input size is bounded and extra write instructions are discarded', () => {
  assert.throws(() => parseReviewReport(JSON.stringify({ ...report, verification: 'ğ'.repeat(300000) })), /512 KB/);
  const parsed = parseReviewReport(JSON.stringify({ ...report, status: 'approved', reviews: [{ ...row, status: 'approved', payload: '<script>' }] }));
  assert.equal(Object.hasOwn(parsed, 'status'), false);
  assert.equal(Object.hasOwn(parsed.reviews[0], 'payload'), false);
});

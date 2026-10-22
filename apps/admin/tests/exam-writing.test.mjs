import { test } from 'node:test';
import assert from 'node:assert/strict';
import { constitutionStyleRevision, stylePackageId } from '../src/content/constitution-style-revision.ts';
import { constitutionProduction } from '../src/content/constitution.ts';
import { installStyleRevision, installConstitutionPackage } from '../src/content/installPackage.ts';
import { migrateWorkspace } from '../src/library/library.ts';
import { emptyWorkspace, makePrompt, parseBackup } from '../src/editorial.ts';
import { examStyleWarnings } from '../src/examWriting.ts';
import { normalizePrompt, productionWarnings } from '../src/production.ts';

test('revision contains forty distinct five-option draft records', () => {
 const w = constitutionStyleRevision();
 assert.equal(w.drafts.length, 40);
 assert.equal(new Set(w.drafts.map(d => normalizePrompt(d.prompt))).size, 40);
 for (const mode of ['quiz', 'compass']) assert.equal(w.drafts.filter(d => d.productionMode === mode).length, 20);
 for (const d of w.drafts) {
   assert.equal(d.status, 'draft'); assert.equal(d.options.length, 5);
   assert.equal(d.options.filter(o => o === d.answer).length, 1);
   assert.deepEqual(productionWarnings(d), [], d.id);
   assert.deepEqual(examStyleWarnings(d), [], d.id);
   assert.ok(d.prompt.includes('1982 Anayasası'));
   assert.ok(d.learningObjective && !d.learningObjective.includes('undefined'));
 }
 assert.deepEqual(parseBackup(JSON.stringify(w)), w);
});
test('revision answer positions are balanced across A-E', () => {
 for (const mode of ['quiz', 'compass']) {
   const rows = constitutionStyleRevision().drafts.filter(d => d.productionMode === mode);
   for (let i = 0; i < 5; i++) assert.equal(rows.filter(d => d.options.indexOf(d.answer) === i).length, 4);
 }
});
test('revision is isolated and re-opening preserves reviewed records', () => {
 const old = installConstitutionPackage(migrateWorkspace(emptyWorkspace()));
 const oldId = old.selectedId;
 old.workspaces[oldId].drafts[0].prompt = 'Kullanıcının düzeltmesi';
 const next = installStyleRevision(old);
 assert.equal(next.selectedId, `${stylePackageId}-workspace`);
 assert.deepEqual(next.workspaces[oldId], old.workspaces[oldId]);
 next.workspaces[next.selectedId].drafts[0].status = 'approved';
 next.workspaces[next.selectedId].drafts[0].explanation = 'Kullanıcı açıklaması';
 assert.deepEqual(installStyleRevision(next), next);
});
test('new production prompts include rules without altering existing drafts', () => {
 const w = constitutionProduction(); const before = structuredClone(w);
 const prompt = makePrompt(w, { single_choice: 10, true_false: 0, fill_blank: 0, flashcard: 0 });
 assert.ok(prompt.includes('TAM BEŞ'));
 assert.ok(prompt.includes('Dört çeldiricinin neden yanlış'));
 assert.ok(prompt.includes('Gerçek sınav sorusunu veya seçeneklerini kopyalama'));
 assert.deepEqual(w, before);
});
test('style warnings are advisory and can flag the first edition', () => {
 const old = constitutionProduction().drafts.find(d => d.productionMode === 'compass');
 assert.ok(examStyleWarnings(old).length > 0);
 assert.equal(old.status, 'draft');
});

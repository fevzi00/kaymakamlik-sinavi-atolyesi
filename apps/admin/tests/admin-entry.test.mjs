import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { legacyCloudError } from '../src/legacyCloudErrors.ts';
import { migrateWorkspace } from '../src/library/library.ts';
import { emptyWorkspace } from '../src/editorial.ts';
import { installMissingPrepared, preparedTotal } from '../src/content/preparedCatalog.ts';
import { reviewItems } from '../src/review.ts';
import { allReviewFilters, emptyReviewReason, filterReviewItems } from '../src/library/reviewList.ts';

test('default entry imports neither Supabase nor the legacy authenticated panel eagerly', () => {
  const source = readFileSync(new URL('../src/App.tsx', import.meta.url), 'utf8');
  assert.ok(!source.includes('LegacyCloudApp'));
  assert.ok(source.includes('<LibraryApp />'));
  assert.ok(!/import\s+.*from\s+['"]\.\/supabaseClient/.test(source));
  assert.ok(!source.includes('supabase.auth'));
  assert.ok(!/import\s+AdminPanel/.test(source));
});

test('cloud network failures explain the unavailable separate backend and never expose credentials', () => {
  for (const error of [new TypeError('Failed to fetch'), { message: 'NetworkError' }, 'fetch failed', new Error('timeout')]) {
    assert.match(legacyCloudError(error), /127\.0\.0\.1:54321/);
    assert.match(legacyCloudError(error), /giriş yapman gerekmez/);
  }
  assert.match(legacyCloudError({ message: 'Invalid login credentials' }), /e-posta veya şifresi geçersiz/);
  assert.ok(!legacyCloudError({ message: 'SECRET TOKEN' }).includes('SECRET TOKEN'));
});

test('cloud entry keeps workshop return outside the authenticated branch and before advanced login', () => {
  const source = readFileSync(new URL('../src/LegacyCloudApp.tsx', import.meta.url), 'utf8');
  assert.ok(source.indexOf('<header className="cloud-return">') < source.indexOf('{session ?'));
  assert.match(source, /onClick=\{onBack\}>← İçerik atölyesine dön/);
  assert.match(source, /Sorulara dön · giriş gerekmiyor/);
  assert.ok(source.indexOf('Sorulara dön') < source.indexOf('Bulut hesabıyla giriş'));
  assert.match(source, /session \? <AdminPanel/);
});

test('empty-state help is wired to explicit loading and recovery, not cloud login or automatic installation', () => {
  const l = migrateWorkspace(emptyWorkspace());
  const before = structuredClone(l);
  assert.equal(emptyReviewReason(l, reviewItems(l)), 'empty');
  const source = readFileSync(new URL('../src/library/ReviewDesk.tsx', import.meta.url), 'utf8');
  assert.match(source, /Bu tarayıcıdaki soru kütüphanesi boş/);
  assert.match(source, /onClick=\{\(\)=>void loadPrepared\(\)\}/);
  assert.match(source, /onClick=\{onLibrary\}>Kütüphane \/ yedek yükleme/);
  assert.match(source, /window.location.origin/);
  assert.match(source, /Giriş yapman gerekmez/);
  assert.match(source, /site verilerini temizleme/);
  const entry = readFileSync(new URL('../src/library/LibraryApp.tsx', import.meta.url), 'utf8');
  assert.match(entry, /onLibrary=\{\(\)=>setView\('backup'\)\}/);
  assert.deepEqual(l, before);
});

test('all-approved questions are filtered, not lost; clearing filters reveals them without revoking decisions', () => {
  const l = installMissingPrepared(migrateWorkspace(emptyWorkspace()));
  for (const w of Object.values(l.workspaces)) for (const d of w.drafts) d.status = 'approved';
  const before = structuredClone(l);
  const items = reviewItems(l);
  assert.equal(filterReviewItems(items, {...allReviewFilters,status:'pending'}).length, 0);
  assert.equal(emptyReviewReason(l, items), 'filtered');
  assert.equal(filterReviewItems(items, {...allReviewFilters,course:'missing',search:'missing'}).length, 0);
  assert.equal(filterReviewItems(items, allReviewFilters).length, preparedTotal);
  assert.deepEqual(l, before);
});

test('archived records are not reported as a fresh empty library and reloading never restores deleted decisions', () => {
  const l = installMissingPrepared(migrateWorkspace(emptyWorkspace()));
  for (const w of Object.values(l.workspaces)) for (const d of w.drafts) { d.archived = true; d.editorialReview = {checks:[],note:'Silme kararı korunacak',reviewedAt:'',contentSnapshot:''}; }
  const items = reviewItems(l);
  assert.equal(items.length, 0);
  assert.equal(emptyReviewReason(l, items), 'inactive');
  assert.deepEqual(installMissingPrepared(l), l);
  assert.equal(emptyReviewReason(migrateWorkspace(emptyWorkspace()), []), 'empty');
});

import { beforeEach, test } from 'node:test';
import assert from 'node:assert/strict';
import { IDBFactory } from 'fake-indexeddb';
import { emptyWorkspace, importDrafts, packagePreview, withStore } from '../src/editorial.ts';
import { addNode, composeSource, deleteNode, loadLibrary, migrateWorkspace, saveLibrary, updateNode, validateLibrary, workspacePath } from '../src/library/library.ts';
import { filterDrafts } from '../src/library/draftFilters.ts';
beforeEach(() => { globalThis.indexedDB = new IDBFactory(); });
const seed = () => migrateWorkspace(emptyWorkspace());
const source = { id: 'source-1', title: 'Kaynak', location: 'resmî bağlantı', checkedAt: '', text: 'Metin', sections: [{ id: 'section-1', name: 'İlk bölüm', location: 'm.1', text: 'Birinci bölüm metni' }] };
test('migration preserves all old drafts, IDs, approvals, notes and source fields', () => {
  const w = emptyWorkspace(); w.summary = 'Eski not';
  w.drafts = importDrafts(JSON.stringify({ summary:'', concepts:[], questions:[{ kind:'flashcard', prompt:'Soru', answer:'Yanıt', explanation:'Açıklama', options:[] }] }), w.source).drafts;
  w.drafts[0].status = 'approved';
  const l = migrateWorkspace(w);
  assert.deepEqual(l.workspaces[l.selectedId], w);
  assert.deepEqual(validateLibrary(l), l);
});
test('initialization preserves legacy storage and does not migrate twice', async () => {
  const w = emptyWorkspace(); w.summary = 'Korunacak';
  await withStore('readwrite', s => s.put(w, 'workspace'));
  const first = await loadLibrary(); const second = await loadLibrary();
  assert.equal(first.selectedId, second.selectedId);
  assert.deepEqual(await withStore('readonly', s => s.get('workspace')), w);
});
test('migration preserves the existing single-workspace recovery point', async () => {
  const previous = emptyWorkspace(); previous.summary = 'Önceki yedek';
  await withStore('readwrite', s => s.put(previous, 'before-restore'));
  const l = await loadLibrary();
  assert.deepEqual(l.recoveries[l.selectedId], previous);
});
test('two topics persist independently and last selected survives reload', async () => {
  let l = await loadLibrary(); const first = l.selectedId;
  l = addNode(l, 'subtopic', l.nodes.find(n => n.kind === 'topic').id, 'İkinci alt konu');
  const second = l.nodes.at(-1).id;
  l.workspaces[first].summary = 'Bir'; l.workspaces[second].summary = 'İki'; l.selectedId = second;
  await saveLibrary(l, 0);
  const reopened = await loadLibrary();
  assert.equal(reopened.workspaces[first].summary, 'Bir'); assert.equal(reopened.workspaces[second].summary, 'İki'); assert.equal(reopened.selectedId, second);
});
test('concurrent stale writers cannot overwrite committed library data', async () => {
  const a = await loadLibrary(); const b = await loadLibrary();
  a.workspaces[a.selectedId].summary = 'Kazanan'; await saveLibrary(a, 0);
  b.workspaces[b.selectedId].summary = 'Eski sekme';
  await assert.rejects(saveLibrary(b, 0), /başka bir sekmede/);
  assert.equal((await loadLibrary()).workspaces[a.selectedId].summary, 'Kazanan');
});
test('concurrent library initialization converges to a single tree', async () => {
  const [a, b] = await Promise.all([loadLibrary(), loadLibrary()]);
  assert.equal(a.selectedId, b.selectedId);
});
test('invalid library save leaves the previous commit untouched', async () => {
  const before = await loadLibrary();
  await assert.rejects(saveLibrary({ ...before, selectedId: 'missing' }, before.revision));
  assert.deepEqual(await loadLibrary(), before);
});
test('full restore preserves one atomic recovery snapshot', async () => {
  const before = await loadLibrary(); const replacement = seed();
  await saveLibrary(replacement, 0, true);
  assert.deepEqual(await withStore('readonly', s => s.get('library-before-restore')), before);
  assert.equal((await loadLibrary()).selectedId, replacement.selectedId);
});
test('tree rejects duplicate names, wrong parents and blank names', () => {
  const l = seed(); const topic = l.nodes.find(n => n.kind === 'topic');
  assert.throws(() => addNode(l, 'course', null, ' ANAYASA HUKUKU '));
  assert.throws(() => addNode(l, 'subtopic', l.nodes[0].id, 'Yanlış'));
  assert.throws(() => addNode(l, 'topic', topic.id, 'Yanlış'));
  assert.throws(() => addNode(l, 'course', null, '   '));
});
test('moving a whole topic updates paths but preserves question and source snapshots', () => {
  let l = seed(); l = addNode(l, 'course', null, 'Yeni ders');
  const topic = l.nodes.find(n => n.kind === 'topic'); const sub = l.selectedId;
  l.workspaces[sub].source.title = 'Orijinal kaynak';
  const next = updateNode(l, topic.id, 'Yeni konu', l.nodes.at(-1).id);
  assert.deepEqual(workspacePath(next, sub), { course:'Yeni ders', topic:'Yeni konu', subtopic:l.workspaces[sub].subtopic });
  assert.equal(next.workspaces[sub].source.title, 'Orijinal kaynak');
  assert.equal(l.workspaces[sub].course, 'Anayasa Hukuku');
});
test('deleting a branch removes only its workspaces/recoveries/links, not common sources', () => {
  let l = seed(); l.sources = [source]; l.links[l.selectedId] = ['section-1']; l.recoveries[l.selectedId] = emptyWorkspace();
  const next = deleteNode(l, l.nodes[0].id);
  assert.equal(next.nodes.length, 0); assert.deepEqual(next.workspaces, {}); assert.deepEqual(next.recoveries, {}); assert.deepEqual(next.links, {}); assert.equal(next.selectedId, null); assert.deepEqual(next.sources, [source]);
  validateLibrary(next);
});
test('source composition includes per-section provenance without inventing a check date', () => {
  const l = seed(); l.sources = [source, { ...source, id:'source-2', title:'İkinci', checkedAt:'2026-10-08', sections:[{ id:'section-2', name:'İkinci bölüm', location:'m.2', text:'İki' }] }];
  const composed = composeSource(l, ['section-1', 'section-2']);
  assert.equal(composed.checkedAt, ''); assert.match(composed.text, /Birinci bölüm metni/); assert.match(composed.text, /İki/); assert.match(composed.location, /m.2/);
  assert.throws(() => composeSource(l, []));
});
test('one source section can be linked from multiple topics', () => {
  let l = seed(); l = addNode(l, 'subtopic', l.nodes[1].id, 'Diğer'); l.sources = [source];
  Object.keys(l.links).forEach(id => { l.links[id] = ['section-1']; });
  assert.equal(Object.keys(validateLibrary(l).links).length, 2);
});
test('invalid backups cannot create cycles, orphans or dangling source links', () => {
  const l = seed();
  const cycle = structuredClone(l); cycle.nodes[0].parentId = cycle.nodes[2].id;
  assert.throws(() => validateLibrary(cycle));
  const missing = structuredClone(l); delete missing.workspaces[missing.selectedId]; assert.throws(() => validateLibrary(missing));
  const dangling = structuredClone(l); dangling.links[dangling.selectedId] = ['unknown']; assert.throws(() => validateLibrary(dangling));
  const reserved = structuredClone(l); reserved.nodes[0].id = '__proto__'; assert.throws(() => validateLibrary(reserved));
});
test('bad legacy data fails migration without being overwritten', async () => {
  await withStore('readwrite', s => s.put({ broken: true }, 'workspace'));
  await assert.rejects(loadLibrary());
  assert.deepEqual(await withStore('readonly', s => s.get('workspace')), { broken: true });
  assert.equal(await withStore('readonly', s => s.get('library-v1')), null);
});
test('archived drafts are searchable but never enter a release', () => {
  const w = emptyWorkspace(); w.drafts = importDrafts(JSON.stringify({ summary:'', concepts:[], questions:[{ kind:'flashcard', prompt:'İLK soru', answer:'Yanıt', explanation:'Açıklama', options:[] }] }), w.source).drafts;
  const d = w.drafts[0]; d.archived = true; d.status = 'approved';
  assert.equal(filterDrafts(w.drafts, {search:'ilk', kind:'flashcard', status:'approved', warningsOnly:true, archive:'archived'}).length, 1);
  assert.equal(filterDrafts(w.drafts, {search:'', kind:'', status:'', warningsOnly:false, archive:'active'}).length, 0);
  assert.throws(() => packagePreview(w, [d.id]));
});

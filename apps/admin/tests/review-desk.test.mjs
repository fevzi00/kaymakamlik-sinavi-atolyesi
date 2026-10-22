import {test} from 'node:test';
import assert from 'node:assert/strict';
import {emptyWorkspace,parseBackup,importDrafts,packagePreview} from '../src/editorial.ts';
import {migrateWorkspace,validateLibrary,saveLibrary,loadLibrary} from '../src/library/library.ts';
import {installMissingPrepared,preparedCatalog,preparedTotal} from '../src/content/preparedCatalog.ts';
import {installAdministrationPackage,installStyleRevision} from '../src/content/installPackage.ts';
import {reviewItems,saveReview,deleteReview,restoreReview,currentReview,contentSnapshot,reviewBlockers,suggestedRevision,relevantEvidence} from '../src/review.ts';
import {reviewChecks} from '../src/reviewTypes.ts';
import 'fake-indexeddb/auto';

const checks=Object.keys(reviewChecks);
function fixture(){const l=installAdministrationPackage(migrateWorkspace(emptyWorkspace()),'income');return {l,item:reviewItems(l)[0]};}

test('optional five-option revision updates the existing identity and corresponding evidence without approving',()=>{
 const l=installMissingPrepared(migrateWorkspace(emptyWorkspace()));const original=reviewItems(l).find(i=>i.draft.id==='constitution-20261009-01-quiz-001');
 const revised=suggestedRevision(original.draft);assert.ok(revised);assert.equal(revised.id,original.draft.id);assert.equal(revised.options.length,5);assert.equal(revised.status,'draft');
 assert.equal(suggestedRevision(revised),undefined);assert.equal(suggestedRevision(fixture().item.draft),undefined);
 const next=saveReview(l,original,revised,'Dil revizyonunu seçtim','draft');assert.equal(reviewItems(next).length,preparedTotal);assert.equal(reviewItems(next).filter(i=>i.draft.status==='approved').length,0);
 assert.match(relevantEvidence(original.workspace,revised),/MADDE 1/);
});

test('relevant evidence extracts only the matching authored section or named constitutional articles',()=>{
 const {item}=fixture();const excerpt=relevantEvidence(item.workspace,item.draft);assert.match(excerpt,/GSYH/);assert.ok(!excerpt.includes('Katma değerden GSYH'));
 const l=installMissingPrepared(migrateWorkspace(emptyWorkspace()));const article=reviewItems(l).find(i=>i.draft.id==='constitution-20261009-01-quiz-003');
 const passage=relevantEvidence(article.workspace,article.draft);assert.match(passage,/MADDE 3/);assert.ok(!passage.includes('MADDE 4'));
 assert.equal(relevantEvidence(emptyWorkspace(),item.draft),undefined);
});

test('catalog loads legacy and source expansion activities without revisions or automatic approval',()=>{
 const l=migrateWorkspace(emptyWorkspace());const before=structuredClone(l);const loaded=installMissingPrepared(l);
 assert.equal(preparedCatalog.length,87);assert.equal(preparedTotal,3374);
 const items=reviewItems(loaded);assert.equal(items.length,preparedTotal);assert.ok(items.every(i=>i.draft.status==='draft'));
 assert.equal(loaded.selectedId,l.selectedId);assert.deepEqual(l,before);
 assert.deepEqual(installMissingPrepared(loaded),loaded);
});

test('loading remaining packages preserves edits, approvals, deleted and archived records',()=>{
 const {l,item}=fixture();const w=l.workspaces[item.workspaceId];
 w.drafts[0].prompt='Editörün metni';w.drafts[0].status='approved';w.drafts[1].archived=true;w.drafts.splice(2,1);
 const prior=structuredClone(w);const loaded=installMissingPrepared(l);
 assert.deepEqual(loaded.workspaces[item.workspaceId],prior);
 assert.deepEqual(installMissingPrepared(loaded),loaded);
});

test('review queue excludes archived and alternate revision copies, not original approvals',()=>{
 const {l,item}=fixture();l.workspaces[item.workspaceId].drafts[0].archived=true;l.workspaces[item.workspaceId].drafts[1].status='approved';
 const withStyle=installStyleRevision(l);const rows=reviewItems(withStyle);
 assert.equal(rows.length,59);assert.ok(!rows.some(i=>i.draft.archived));assert.equal(rows.filter(i=>i.draft.status==='approved').length,1);
});

test('single-click approval stores timestamp and note without inventing checklist evidence',()=>{
 const {l,item}=fixture();const before=structuredClone(l);
 const next=saveReview(l,item,item.draft,'Kaynağı kontrol ettim.','approved','2026-10-12T08:00:00.000Z');
 const approved=next.workspaces[item.workspaceId].drafts[0];assert.equal(approved.status,'approved');
 assert.equal(currentReview(approved).note,'Kaynağı kontrol ettim.');assert.equal(currentReview(approved).reviewedAt,'2026-10-12T08:00:00.000Z');
 assert.deepEqual(currentReview(approved).checks,[]);
 assert.equal(reviewItems(next).filter(i=>i.draft.status==='approved').length,1);assert.deepEqual(l,before);
 assert.deepEqual(parseBackup(JSON.stringify(next.workspaces[item.workspaceId])),next.workspaces[item.workspaceId]);
 assert.deepEqual(validateLibrary(JSON.parse(JSON.stringify(next))),next);
});

test('saving changed content revokes approval, but explicit approval can save and approve in one action',()=>{
 const {l,item}=fixture();const approved=saveReview(l,item,item.draft,'İlk not','approved');
 const chosen=reviewItems(approved)[0];const edited={...chosen.draft,prompt:'Düzeltilmiş soru metni'};
 const explicit=saveReview(approved,chosen,edited,'Dili düzenledim','approved');assert.equal(reviewItems(explicit)[0].draft.status,'approved');
 const changed=saveReview(approved,chosen,edited,'Dili düzenledim','draft');const d=changed.workspaces[item.workspaceId].drafts[0];
 assert.equal(d.status,'draft');assert.deepEqual(currentReview(d).checks,[]);assert.equal(currentReview(d).reviewedAt,'');assert.equal(currentReview(d).note,'Dili düzenledim');
 assert.equal(currentReview({...chosen.draft,answer:'Başka cevap'}),undefined);
});

test('correction request requires a note and is never an automatic approval',()=>{
 const {l,item}=fixture();assert.throws(()=>saveReview(l,item,item.draft,'  ','review'),/not yaz/);
 const next=saveReview(l,item,item.draft,'Dayanağı yeniden kontrol et','review');
 const d=next.workspaces[item.workspaceId].drafts[0];assert.equal(d.status,'review');assert.deepEqual(currentReview(d).checks,[]);assert.equal(d.editorialReview.reviewedAt,'');
});

test('technical errors, duplicate options and same-mode stems block approval',()=>{
 const {l,item}=fixture();const peers=reviewItems(l).map(i=>i.draft);
 assert.ok(reviewBlockers({...item.draft,answer:'Seçeneklerde yok'},peers).length>0);
 assert.ok(reviewBlockers({...item.draft,options:['A',' A ','B','C','D'],answer:'A'},peers).some(s=>/tekrar/i.test(s)));
 assert.ok(reviewBlockers({...item.draft,options:['A','B'],answer:'A'},peers).some(s=>/beş/.test(s)));
 l.workspaces[item.workspaceId].drafts[1]={...item.draft,id:'another-question'};
 assert.throws(()=>saveReview(l,item,item.draft,'','approved'),/tekrarı/);
});

test('a stale editor cannot overwrite a newer question or decision',()=>{
 const {l,item}=fixture();const changed=structuredClone(l);changed.workspaces[item.workspaceId].drafts[0].explanation='Yeni açıklama';
 assert.throws(()=>saveReview(changed,item,item.draft,'','approved'),/başka bir işlemde/);
 const approved=saveReview(l,item,item.draft,'','approved');
 assert.throws(()=>saveReview(approved,item,item.draft,'','draft'),/başka bir işlemde/);
});

test('old backups remain valid and imported AI questions cannot carry a review decision',()=>{
 const {l,item}=fixture();assert.equal(parseBackup(JSON.stringify(l.workspaces[item.workspaceId])).drafts[0].editorialReview,undefined);
 const approved=saveReview(l,item,item.draft,'','approved');const d=reviewItems(approved)[0].draft;
 const imported=importDrafts(JSON.stringify({summary:'',concepts:[],questions:[d]}),l.workspaces[item.workspaceId].source);
 assert.equal(imported.drafts[0].status,'draft');assert.equal(imported.drafts[0].editorialReview,undefined);
});

test('malformed review backups are rejected without dropping older fields',()=>{
 const {l,item}=fixture();
 for(const review of [null,{}, {checks:['fake'],note:'',reviewedAt:'',contentSnapshot:''},{checks:['source','source'],note:'',reviewedAt:'',contentSnapshot:''},{checks:[],note:'',reviewedAt:'yesterday',contentSnapshot:''},{checks:[],note:'x'.repeat(4001),reviewedAt:'',contentSnapshot:''}]) {
  const w=structuredClone(l.workspaces[item.workspaceId]);w.drafts[0].editorialReview=review;
  assert.throws(()=>parseBackup(JSON.stringify(w)),/editör kontrol/);
 }
});

test('content signature tracks source, answer, options and teaching metadata',()=>{
 const {item}=fixture();for(const patch of [{answer:'Başka'},{options:[...item.draft.options].reverse()},{source:{...item.draft.source,location:'Başka kaynak'}},{difficulty:3},{learningObjective:'Başka kazanım'}]) assert.notEqual(contentSnapshot({...item.draft,...patch}),contentSnapshot(item.draft));
});

test('review approval persists on reload and stale-tab save cannot overwrite it',async()=>{
 const initial=await loadLibrary();const prepared=installMissingPrepared(initial);const installed=await saveLibrary(prepared,initial.revision);
 const item=reviewItems(installed).find(i=>i.draft.options.length===5);const approved=saveReview(installed,item,item.draft,'Kalıcı kontrol','approved');await saveLibrary(approved,installed.revision);
 const reload=await loadLibrary();const saved=reviewItems(reload).find(i=>i.key===item.key).draft;assert.equal(saved.status,'approved');assert.equal(currentReview(saved).note,'Kalıcı kontrol');
 await assert.rejects(saveLibrary(installed,installed.revision),/başka bir sekmede/);
});

test('old approvals, partial checks, edited texts and deletion notes survive the new workflow',()=>{
 const {l,item}=fixture();const w=l.workspaces[item.workspaceId];
 w.drafts[0]={...w.drafts[0],status:'approved',editorialReview:{checks,note:'Önceki onay',reviewedAt:'2026-10-12T08:00:00.000Z',contentSnapshot:contentSnapshot(w.drafts[0])}};
 w.drafts[1]={...w.drafts[1],prompt:'Kullanıcının düzenlediği soru',status:'review',editorialReview:{checks:['source'],note:'Bu soruyu sil',reviewedAt:'',contentSnapshot:contentSnapshot({...w.drafts[1],prompt:'Kullanıcının düzenlediği soru'})}};
 const before=structuredClone(w);const updated=installMissingPrepared(validateLibrary(JSON.parse(JSON.stringify(l))));
 assert.deepEqual(updated.workspaces[item.workspaceId],before);
 const chosen=reviewItems(updated).find(i=>i.draft.id===item.draft.id);
 const saved=saveReview(updated,chosen,chosen.draft,'Nota ek bilgi','draft');const d=reviewItems(saved).find(i=>i.key===chosen.key).draft;
 assert.equal(d.status,'approved');assert.deepEqual(d.editorialReview.checks,checks);assert.equal(d.editorialReview.reviewedAt,'2026-10-12T08:00:00.000Z');
 assert.equal(saved.workspaces[item.workspaceId].drafts[1].editorialReview.note,'Bu soruyu sil');
});

test('note-only save preserves a correction request until the user explicitly approves it',()=>{
 const {l,item}=fixture();const requested=saveReview(l,item,item.draft,'İki seçenek aynı','review');const chosen=reviewItems(requested)[0];
 const saved=saveReview(requested,chosen,chosen.draft,'İki seçenek aynı; üçüncüyü değiştir','draft');assert.equal(reviewItems(saved)[0].draft.status,'review');
});

test('recoverable delete excludes the question from review and publication while preserving text and notes',()=>{
 const {l,item}=fixture();const approved=saveReview(l,item,item.draft,'Kullanıcının notu','approved');const chosen=reviewItems(approved)[0];const before=structuredClone(approved);
 const removed=deleteReview(approved,chosen,chosen.draft,'Silinme gerekçesi');const w=removed.workspaces[item.workspaceId];const deleted=w.drafts[0];
 assert.equal(reviewItems(removed).length,59);assert.equal(deleted.archived,true);assert.equal(deleted.editorialReview.note,'Silinme gerekçesi');assert.equal(deleted.prompt,chosen.draft.prompt);assert.deepEqual(approved,before);
 assert.throws(()=>packagePreview(w,[deleted.id]),/aktif/);assert.deepEqual(installMissingPrepared(removed).workspaces[item.workspaceId],w);
 const restored=restoreReview(removed,item.workspaceId,deleted);assert.equal(reviewItems(restored).length,60);assert.equal(restored.workspaces[item.workspaceId].drafts[0].status,'approved');assert.equal(restored.workspaces[item.workspaceId].drafts[0].editorialReview.note,'Silinme gerekçesi');
 assert.equal(parseBackup(JSON.stringify(w)).drafts[0].archived,true);
});

test('delete and undo reject stale records rather than overwriting another decision',()=>{
 const {l,item}=fixture();const modified=saveReview(l,item,item.draft,'Yeni not','draft');
 assert.throws(()=>deleteReview(modified,item,item.draft,''),/başka bir işlemde/);
 const removed=deleteReview(l,item,item.draft,'Sil');const deleted=structuredClone(removed.workspaces[item.workspaceId].drafts[0]);
 removed.workspaces[item.workspaceId].drafts[0].editorialReview.note='Başka sekmenin notu';assert.throws(()=>restoreReview(removed,item.workspaceId,deleted),/başka bir işlemde/);
});

test('recoverable deletion and undo persist across an IndexedDB reload without losing other reviews',async()=>{
 const initial=await loadLibrary();const item=reviewItems(initial).find(i=>i.draft.status==='approved');
 const removed=deleteReview(initial,item,item.draft,'Yeniden yazılacak');await saveLibrary(removed,initial.revision);
 const reopened=await loadLibrary();const deleted=reopened.workspaces[item.workspaceId].drafts.find(d=>d.id===item.draft.id);
 assert.equal(deleted.archived,true);assert.equal(deleted.editorialReview.note,'Yeniden yazılacak');assert.ok(!reviewItems(reopened).some(i=>i.key===item.key));
 const restored=restoreReview(reopened,item.workspaceId,deleted);await saveLibrary(restored,reopened.revision);
 const final=await loadLibrary();assert.equal(reviewItems(final).find(i=>i.key===item.key).draft.status,'approved');
 const otherBefore=reviewItems(initial).filter(i=>i.key!==item.key).map(i=>i.draft);const otherAfter=reviewItems(final).filter(i=>i.key!==item.key).map(i=>i.draft);assert.deepEqual(otherAfter,otherBefore);
});

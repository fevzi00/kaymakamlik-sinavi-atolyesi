import test from 'node:test';
import assert from 'node:assert/strict';
import {approveActiveForPublication} from '../src/bulkApproval.ts';
import {migrateWorkspace} from '../src/library/library.ts';
import {emptyWorkspace} from '../src/editorial.ts';
import {installAuthoredWorkspace} from '../src/content/installPackage.ts';
import {buildAuthoredPackage} from '../src/content/authoredPackage.ts';
import {finalBatchSpecs} from '../src/content/final-batch/index.ts';
import {reviewItems,currentReview,contentSnapshot} from '../src/review.ts';
import {buildMobilePackage,mobileCandidates} from '../src/mobilePublication.ts';
const at='2026-10-14T00:00:00.000Z';
function fixture(){const s=finalBatchSpecs[0];return installAuthoredWorkspace(migrateWorkspace(emptyWorkspace()),s.id,buildAuthoredPackage(s));}
test('explicit bulk authorization approves drafts and correction requests, preserves notes, excludes archives and leaves source checks empty',async()=>{
 const l=fixture(),items=reviewItems(l);items[0].draft.status='review';items[0].draft.editorialReview={checks:[],note:'Korunacak eski not',reviewedAt:'',contentSnapshot:contentSnapshot(items[0].draft)};
 items[1].draft.archived=true;const before=structuredClone(l);
 const r=approveActiveForPublication(l,'Kullanıcının açık kararı',at);
 assert.deepEqual(l,before);assert.equal(r.total,23);assert.equal(r.changedKeys.length,23);
 const active=reviewItems(r.library);for(const i of active){assert.equal(i.draft.status,'approved');assert.ok(currentReview(i.draft));assert.deepEqual(i.draft.editorialReview.checks,[]);}
 assert.equal(active[0].draft.editorialReview.note,'Korunacak eski not');
 assert.deepEqual(r.library.workspaces[l.selectedId].drafts[1],before.workspaces[l.selectedId].drafts[1]);
 assert.deepEqual(approveActiveForPublication(r.library,'Açık karar',at).library,r.library);
 assert.equal((await buildMobilePackage(r.library,mobileCandidates(r.library).map(i=>i.key),at)).package.items.length,23);
});
test('missing authorization, invalid date and technical errors abort without changing any record',()=>{
 const l=fixture();assert.throws(()=>approveActiveForPublication(l,'',at),/kararı/u);
 assert.throws(()=>approveActiveForPublication(l,'Açık karar','2026-10-14'),/tarihi/u);
 reviewItems(l)[0].draft.options.pop();const before=structuredClone(l);
 assert.throws(()=>approveActiveForPublication(l,'Açık karar',at),/teknik yayın engelleri/u);assert.deepEqual(l,before);
});

import {test} from 'node:test';
import assert from 'node:assert/strict';
import {readReviewFilters,readReviewCursor,defaultReviewFilters,reviewFilterKey,reviewCursorKey} from '../src/library/reviewPosition.ts';
import {filterReviewItems} from '../src/library/reviewList.ts';
import {reviewItems,saveReview,deleteReview} from '../src/review.ts';
import {migrateWorkspace,saveLibrary,loadLibrary,readLibraryRecovery} from '../src/library/library.ts';
import {emptyWorkspace} from '../src/editorial.ts';
import {installAdministrationPackage} from '../src/content/installPackage.ts';
import 'fake-indexeddb/auto';

const reader = values => ({getItem:key=>values[key]??null});
test('resume preferences survive new sessions and migrate the old pending queue to unreviewed',()=>{
 const session=reader({'exam-review-filters-v1':JSON.stringify({...defaultReviewFilters,status:'pending'}),'exam-review-cursor-v1':'old'});
 assert.equal(readReviewFilters(reader({}),session).status,'draft');
 assert.equal(readReviewCursor(reader({}),session),'old');
 const stored={...defaultReviewFilters,status:'review',course:'Ekonomi'};
 assert.deepEqual(readReviewFilters(reader({[reviewFilterKey]:JSON.stringify(stored)}),reader({})),stored);
 assert.equal(readReviewCursor(reader({[reviewCursorKey]:'persistent'}),session),'persistent');
 assert.deepEqual(readReviewFilters(reader({[reviewFilterKey]:'bad JSON'}),session),defaultReviewFilters);
 const unavailable={getItem(){throw new Error('blocked');}};
 assert.deepEqual(readReviewFilters(unavailable,session),defaultReviewFilters);
 assert.equal(readReviewCursor(unavailable,session),'');
});

test('recovery preserves reviewed edits, notes, soft deletions, and mobile publication; resume skips reviewed items',async()=>{
 const initial=await loadLibrary();
 const fresh=installAdministrationPackage(migrateWorkspace(emptyWorkspace()),'income');
 const saved=await saveLibrary(fresh,initial.revision);
 let backup=structuredClone(fresh);
 let item=reviewItems(backup)[0];
 backup=saveReview(backup,item,{...item.draft,prompt:'Editörün düzelttiği özgün soru'},'Kaynak doğrulandı','approved');
 item=reviewItems(backup)[1];backup=saveReview(backup,item,item.draft,'Açıklama yeniden yazılmalı','review');
 item=reviewItems(backup)[2];backup=deleteReview(backup,item,item.draft,'Tekrar ettiği için çıkarıldı');
 backup.mobilePublication={packageId:'kaymakam-recovery-test',version:1,createdAt:'2026-10-12T20:25:16.000Z',selectedKeys:[reviewItems(backup)[0].key]};
 await saveLibrary(backup,saved.revision,true);
 const recovered=await loadLibrary();
 assert.deepEqual(recovered.workspaces,backup.workspaces);
 assert.deepEqual(recovered.mobilePublication,backup.mobilePublication);
 assert.deepEqual(await readLibraryRecovery(),saved);
 const queue=filterReviewItems(reviewItems(recovered),defaultReviewFilters);
 assert.equal(queue.length,57);
 assert.ok(queue.every(i=>i.draft.status==='draft'&&!i.draft.archived));
 assert.equal(reviewItems(recovered)[1].draft.editorialReview.note,'Açıklama yeniden yazılmalı');
});

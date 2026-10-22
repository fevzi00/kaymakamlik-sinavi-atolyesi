import {test} from 'node:test';
import assert from 'node:assert/strict';
import {editorProposals,editorProposal,proposedDraft,hasDeletionNote} from '../src/content/editor-proposals-20261013.ts';
import {installMissingPrepared,preparedTotal} from '../src/content/preparedCatalog.ts';
import {reviewItems,saveReview,reviewBlockers} from '../src/review.ts';

function fixture(){
 const l=installMissingPrepared({schema:1,revision:0,selectedId:null,nodes:[],workspaces:{},recoveries:{},sources:[],links:{}});
 for(const p of editorProposals){const w=Object.values(l.workspaces).find(w=>w.drafts.some(d=>d.id===p.id));w.drafts=w.drafts.map(d=>d.id===p.id?structuredClone(p.before):d);}
 return l;
}
test('seven corrections preserve identity, learning mode and original notes; preview never writes or approves',()=>{
 const l=fixture(),unchanged=structuredClone(l);
 assert.equal(editorProposals.length,7);assert.equal(new Set(editorProposals.map(p=>p.id)).size,7);
 for(const p of editorProposals){
  const original=reviewItems(l).find(i=>i.draft.id===p.id).draft;
  assert.equal(editorProposal(original),p);
  const edited=proposedDraft(original,p);
  assert.equal(edited.id,original.id);assert.equal(edited.kind,original.kind);assert.equal(edited.productionMode,original.productionMode);
  assert.equal(edited.status,'review');assert.deepEqual(edited.editorialReview,original.editorialReview);
  assert.deepEqual(reviewBlockers(edited,reviewItems(l).map(i=>i.draft)),[],p.id);
 }
 assert.deepEqual(l,unchanged);
});
test('a newer answer, wording, note, approval or archive hides stale suggestions',()=>{
 for(const p of editorProposals){
  const variants=[{...p.before,prompt:'Yeni soru'},{...p.before,answer:'Yeni cevap'},{...p.before,status:'approved'},{...p.before,archived:true},{...p.before,editorialReview:{...p.before.editorialReview,note:'Yeni istek'}}];
  for(const changed of variants){assert.equal(editorProposal(changed),undefined);assert.throws(()=>proposedDraft(changed,p),/artık geçerli değil/);}
 }
});
test('explicit save returns corrected text to draft review, retaining note and all unrelated records',()=>{
 const l=fixture(),p=editorProposals[1],item=reviewItems(l).find(i=>i.draft.id===p.id);
 const edited=proposedDraft(item.draft,p);
 const next=saveReview(l,item,edited,item.draft.editorialReview.note,'draft');
 const changed=reviewItems(next).find(i=>i.draft.id===p.id).draft;
 assert.equal(changed.status,'draft');assert.equal(changed.editorialReview.note,item.draft.editorialReview.note);
 assert.equal(changed.editorialReview.reviewedAt,'');assert.equal(editorProposal(changed),undefined);
 for(const i of reviewItems(l).filter(i=>i.draft.id!==p.id))assert.deepEqual(reviewItems(next).find(n=>n.key===i.key).draft,i.draft);
 assert.equal(reviewItems(next).length,preparedTotal);
});
test('deletion-note hints do not archive or rewrite questions and ignore closed reviews',()=>{
 for(const note of ['silinecek soru','soru gereksiz. basit. silelim','silincek']){
  const d={...editorProposals[0].before,editorialReview:{...editorProposals[0].before.editorialReview,note}};
  const before=structuredClone(d);assert.equal(hasDeletionNote(d),true);assert.deepEqual(d,before);
  assert.equal(hasDeletionNote({...d,status:'approved'}),false);assert.equal(hasDeletionNote({...d,archived:true}),false);
 }
 assert.equal(hasDeletionNote(editorProposals[0].before),false);
});
test('revised distractors stay within the same concept family and fill-blank answers match grammar',()=>{
 const patches=editorProposals.map(p=>proposedDraft(p.before,p));
 const blank=patches.filter(d=>d.kind==='fill_blank');assert.equal(blank.length,5);
 for(const d of blank){assert.equal((d.prompt.match(/___/g)??[]).length,1);assert.equal(d.options.length,4);assert.equal(d.options.filter(o=>o===d.answer).length,1);}
 assert.deepEqual(patches[1].options,['Cumhurbaşkanlığı kararnamelerine','yönetmeliklere','genelgelere','kanunlara']);
 assert.equal(patches[4].answer,'toplam hanehalkı sayısına');
 assert.equal(patches[5].answer,'aldığı göç');
 assert.equal(patches[6].answer,'MAKS ve ADNKS');assert.equal(patches[6].options.length,5);
});

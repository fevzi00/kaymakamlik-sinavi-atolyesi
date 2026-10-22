import test from 'node:test';
import assert from 'node:assert/strict';
import {sourceExpansionSpecs} from '../src/content/source-expansion/index.ts';
import {buildAuthoredPackage} from '../src/content/authoredPackage.ts';
import {installAuthoredWorkspace} from '../src/content/installPackage.ts';
import {migrateWorkspace} from '../src/library/library.ts';
import {emptyWorkspace} from '../src/editorial.ts';
import {installMissingPrepared} from '../src/content/preparedCatalog.ts';
import {reviewBlockers} from '../src/review.ts';

test('PDF expansion is authored, sourced, draft-only and globally unique',()=>{
 const ids=new Set(),prompts=new Set();
 assert.equal(sourceExpansionSpecs.length,15);
 for(const spec of sourceExpansionSpecs){
  const w=buildAuthoredPackage(spec);
  assert.equal(w.drafts.length,40);
  assert.equal(w.drafts.filter(d=>d.productionMode==='quiz').length,10);
  assert.equal(new Set(w.drafts.map(d=>d.productionMode)).size,6);
  for(const d of w.drafts){
   assert.equal(d.status,'draft');assert.ok(d.learningObjective);assert.ok(d.sourceReference);
   assert.ok(d.explanation);assert.ok(!ids.has(d.id));ids.add(d.id);
   const p=d.prompt.normalize('NFC').toLocaleLowerCase('tr').replace(/\s+/gu,' ').trim();
   assert.ok(!prompts.has(p),`duplicate: ${p}`);prompts.add(p);
   if(d.options.length){assert.ok(d.options.includes(d.answer));assert.equal(new Set(d.options).size,d.options.length);}
  }
 }
});
test('installing twice preserves editor decisions and deletions',()=>{
 const spec=sourceExpansionSpecs[0];
 let library=installAuthoredWorkspace(migrateWorkspace(emptyWorkspace()),spec.id,buildAuthoredPackage(spec));
 const key=`${spec.id}-workspace`;
 library.workspaces[key].drafts[0].prompt='Editörün kendi düzenlemesi';
 library.workspaces[key].drafts[0].status='approved';
 library.workspaces[key].drafts.pop();
 const after=installAuthoredWorkspace(library,spec.id,buildAuthoredPackage(spec));
 assert.deepEqual(after.workspaces[key],library.workspaces[key]);
 assert.deepEqual(after.mobilePublication,library.mobilePublication);
});
test('new drafts have no technical blockers in the complete legacy-plus-expansion catalog',()=>{
 const library=installMissingPrepared(migrateWorkspace(emptyWorkspace()));
 const all=Object.values(library.workspaces).flatMap(w=>w.drafts);
 for(const d of all.filter(d=>d.id.startsWith('pdf-20261013-')))assert.deepEqual(reviewBlockers(d,all),[],d.id);
});

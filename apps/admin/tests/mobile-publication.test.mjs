import {test,beforeEach} from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';
import 'fake-indexeddb/auto';
import {buildMobilePackage,canonicalJson,mobileCandidates,mobileBlockers} from '../src/mobilePublication.ts';
import {emptyWorkspace,withStore} from '../src/editorial.ts';
import {migrateWorkspace,validateLibrary,loadLibrary,saveLibrary} from '../src/library/library.ts';
import {installAdministrationPackage,installStyleRevision} from '../src/content/installPackage.ts';
import {reviewItems,contentSnapshot} from '../src/review.ts';

const at='2026-10-12T12:00:00.000Z';
const fixture=JSON.parse(readFileSync(new URL('../../../contracts/fixtures/mobile-package-v1.json',import.meta.url),'utf8'));
function libraryFixture(){
 const l=installAdministrationPackage(migrateWorkspace(emptyWorkspace()),'productionCosts');
 const course=l.nodes.find(n=>n.kind==='course'&&n.title==='Ekonomi');const oldCourse=course.id;course.id='course-economics';
 const topic=l.nodes.find(n=>n.kind==='topic'&&n.parentId===oldCourse);const oldTopic=topic.id;topic.id='topic-costs';topic.parentId=course.id;
 for(const n of l.nodes)if(n.parentId===oldTopic)n.parentId=topic.id;
 l.mobilePublication={packageId:'kaymakam-fixture',version:1,createdAt:at,selectedKeys:[]};
 const rows=['quiz','trueFalse','fillBlank','flashcard','recall','compass'].map(m=>reviewItems(l).find(i=>i.workspaceId===l.selectedId&&i.draft.productionMode===m));
 for(const i of rows)i.draft.status='approved';
 return {l,rows,keys:rows.map(i=>i.key)};
}
beforeEach(async()=>{await withStore('readwrite',s=>s.clear());});

test('exporter exactly reproduces the checked-in six-mode Dart interoperability fixture',async()=>{
 const {l,keys}=libraryFixture();const before=structuredClone(l);const built=await buildMobilePackage(l,keys,at);
 assert.deepEqual(built.package,fixture);assert.deepEqual(l,before);
 const {checksum,...body}=fixture;
 assert.equal(checksum,createHash('sha256').update(canonicalJson(body),'utf8').digest('hex'));
 assert.equal(built.publication.version,2);
 assert.equal(new Set(fixture.items.map(i=>i.payload.production_mode)).size,6);
});
test('only active approval candidates are offered; alternate style copies never enter publication',()=>{
 const {l,rows}=libraryFixture();rows[1].draft.archived=true;rows[2].draft.status='review';
 const withAlternative=installStyleRevision(l);const w=withAlternative.workspaces[withAlternative.selectedId];w.drafts[0].status='approved';
 assert.equal(mobileCandidates(withAlternative).length,4);
});
test('source metadata, exact topic IDs, access, difficulty and original option order survive mapping',async()=>{
 const {l,rows,keys}=libraryFixture();l.workspaces[l.selectedId].access='premium';
 const {package:p}=await buildMobilePackage(l,keys,at);
 for(const item of p.items){assert.equal(item.payload.access,'premium');assert.equal(item.payload.course_id,'course-economics');assert.equal(item.payload.topic_id,'topic-costs');assert.equal(item.payload.subtopic_id,l.selectedId);}
 const quiz=p.items.find(i=>i.payload.production_mode==='quiz');const original=rows[0].draft;
 assert.deepEqual(quiz.payload.options.map(o=>o.text),original.options);
 assert.equal(quiz.payload.options.find(o=>o.key===quiz.payload.correct).text,original.answer);
 assert.equal(quiz.payload.source_reference,original.sourceReference);
 assert.equal(quiz.payload.source.checked_at,original.source.checkedAt);
 const blank=p.items.find(i=>i.kind==='fill_blank');assert.equal(blank.payload.distractors.length,3);
 assert.equal(blank.payload.blanks[0].answers[0],rows[2].draft.answer);
});
test('private editorial notes, evidence bodies and review checkboxes are not mobile payloads',async()=>{
 const {l,rows,keys}=libraryFixture();rows[0].draft.editorialReview={checks:[],note:'PRIVATE REVIEW NOTE',reviewedAt:at,contentSnapshot:contentSnapshot(rows[0].draft)};
 l.workspaces[l.selectedId].source.text='PRIVATE FULL SOURCE';
 const raw=JSON.stringify((await buildMobilePackage(l,keys,at)).package);
 assert.ok(!raw.includes('PRIVATE'));assert.ok(!raw.includes('editorialReview'));assert.ok(!raw.includes('"checks":'));
});
test('stale approval snapshot, four-option classic question and bad dates block export',async()=>{
 for(const mutate of [
  d=>{d.editorialReview={checks:[],note:'',reviewedAt:at,contentSnapshot:'stale'};},
  d=>{d.options.pop();},d=>{d.source.checkedAt='2026-02-30';},d=>{d.difficulty=undefined;},
  d=>{d.learningObjective='';},d=>{d.explanation='';},
 ]){const {l,rows,keys}=libraryFixture();mutate(rows[0].draft);assert.ok(mobileBlockers(rows[0],reviewItems(l)).length);await assert.rejects(buildMobilePackage(l,keys,at));}
});
test('draft, review, archived and missing selections fail atomically',async()=>{
 for(const status of ['draft','review']){const {l,rows,keys}=libraryFixture();rows[0].draft.status=status;await assert.rejects(buildMobilePackage(l,keys,at));}
 const {l,rows,keys}=libraryFixture();rows[0].draft.archived=true;await assert.rejects(buildMobilePackage(l,keys,at));
 await assert.rejects(buildMobilePackage(l,['missing'],at));await assert.rejects(buildMobilePackage(l,[],at));await assert.rejects(buildMobilePackage(l,[keys[1],keys[1]],at));
});
test('same package and item identities survive later versions, while omitted items leave the snapshot',async()=>{
 const {l,keys}=libraryFixture();const first=await buildMobilePackage(l,keys,at);l.mobilePublication=first.publication;
 const second=await buildMobilePackage(l,keys.slice(1),at);
 assert.equal(second.package.package_id,first.package.package_id);assert.equal(second.package.version,3);
 assert.equal(second.package.items.length,5);
 assert.deepEqual(second.package.items.map(i=>i.id),first.package.items.filter(i=>i.payload.production_mode!=='quiz').map(i=>i.id));
});
test('canonical integrity is independent from JSON key order and preserves Turkish/Unicode strings',()=>{
 assert.equal(canonicalJson({z:'İı şğ ² − 😀',a:[1,true,null]}),canonicalJson({a:[1,true,null],z:'İı şğ ² − 😀'}));
 assert.notEqual(canonicalJson({a:1}),canonicalJson({a:'1'}));
});
test('invalid version metadata is rejected while old libraries remain valid',()=>{
 const {l}=libraryFixture();for(const change of [{version:0},{version:1.5},{packageId:'bad_id'},{createdAt:'today'},{selectedKeys:[1]}])assert.throws(()=>validateLibrary({...l,mobilePublication:{...l.mobilePublication,...change}}));
 delete l.mobilePublication;assert.deepEqual(validateLibrary(l),l);
});
test('stale tabs cannot overwrite publication versions; restoring older content keeps the latest publisher record',async()=>{
 const current=await loadLibrary();const l=libraryFixture().l;l.revision=current.revision;
 const first=await saveLibrary(l,current.revision);const built=await buildMobilePackage(first,libraryFixture().keys,at);
 const saved=await saveLibrary({...first,mobilePublication:built.publication},first.revision);
 await assert.rejects(saveLibrary(first,first.revision),/başka bir sekmede/);
 const restored=await saveLibrary(first,saved.revision,true);
 assert.equal(restored.mobilePublication.version,2);assert.equal(restored.mobilePublication.packageId,'kaymakam-fixture');
 const next=await buildMobilePackage(restored,restored.mobilePublication.selectedKeys,at);assert.equal(next.package.version,3);
});

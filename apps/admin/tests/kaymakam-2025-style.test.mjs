import {test} from 'node:test';
import assert from 'node:assert/strict';
import {kaymakam2025StyleReference,kaymakam2025StyleRules} from '../src/content/kaymakam2025-style-reference.ts';
import {kaymakamWritingGuide} from '../src/examWriting.ts';
import {emptyWorkspace,makePrompt} from '../src/editorial.ts';
import {batchPrompt} from '../src/production.ts';
import {productionModes} from '../src/productionTypes.ts';
import {constitutionProduction} from '../src/content/constitution.ts';

test('reference distinguishes pages, questions and partial official comparison',()=>{
 const r=kaymakam2025StyleReference;
 assert.equal(r.inspectedPreviewPages,86);assert.equal(r.observedDistinctQuestions,78);assert.equal(r.officialFieldQuestionCount,78);
 assert.equal(r.verification,'partial-official-sample-comparison');assert.equal(r.comparedOfficialQuestions.length,8);
 assert.match(r.limitation,/ayrıca doğrulanmadı/);assert.equal(r.officialSamplePdfUrl.startsWith('https://dokuman.osym.gov.tr/'),true);
 assert.equal(r.inferredSubjectBlocks.reduce((n,b)=>n+b.lastQuestion-b.firstQuestion+1,0),78);
 assert.deepEqual(r.repeatedOrContinuedQuestions,[5,12,13,25,28,67,68]);
 assert.equal(Object.hasOwn(r,'drafts'),false);assert.equal(Object.hasOwn(r,'answers'),false);
});

test('legacy generation includes the reference guide without mutating reviewed content',()=>{
 const w=constitutionProduction();w.drafts[0].status='approved';w.drafts[0].prompt='Kullanıcının kendi metni';
 w.drafts[1].status='review';w.drafts[1].explanation='Kullanıcının açıklaması';const before=structuredClone(w);
 const prompt=makePrompt(w,{single_choice:1,true_false:0,fill_blank:0,flashcard:0});
 assert.ok(prompt.includes(kaymakam2025StyleRules));assert.deepEqual(w,before);
 assert.ok(prompt.includes('tam beş, fill_blank için tam dört'));
 assert.ok(!prompt.includes('en az iki seçenek'));assert.ok(!prompt.includes('3–5 seçenek'));
});

test('all six batch modes retain their identity, real source data and the style guide',()=>{
 for(const mode of Object.keys(productionModes)) {
  const w={...emptyWorkspace(),source:{title:'Test öğretim kaynağı',location:'Bölüm 1',checkedAt:'2026-10-12',text:'Yalnız test kaynağı. Gerçek sınav sorusu değildir.'},productionPlanReason:'Test kapsamı',productionTargets:{[mode]:[1,0,0]}};
  const before=structuredClone(w);const prompt=batchPrompt(w,{mode,level:1,count:1},'Test kazanımı');
  assert.ok(prompt.includes(kaymakam2025StyleRules));assert.ok(prompt.includes(`productionMode: "${mode}"`));
  assert.ok(prompt.includes(w.source.text));assert.deepEqual(w,before);assert.equal(w.drafts.length,0);
 }
});

test('guidance includes genuine format variety and independent verification rather than near copying',()=>{
 for(const text of ['önermeler','olay','tablo/rol çifti','fonksiyon','bağımsız hesap','güncel birincil','İsmi/geçen tarihi/sayıyı değiştirip','resmî ÖSYM yönergesi değildir','görsele veya eksik tabloya','kaynak yoksa']) assert.ok(kaymakam2025StyleRules.includes(text),text);
 assert.ok(kaymakamWritingGuide.includes('yakın yeniden yazım yapma'));
 assert.ok(kaymakamWritingGuide.includes('TAM BEŞ'));assert.ok(kaymakamWritingGuide.includes('TAM DÖRT'));
});

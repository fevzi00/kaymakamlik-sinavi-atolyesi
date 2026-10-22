import { test } from 'node:test';
import assert from 'node:assert/strict';
import { economicsPackage } from '../src/content/economics-foundations.ts';
import { historyPackage } from '../src/content/national-struggle.ts';
import { populationPackage } from '../src/content/population-indicators.ts';
import { topicSourcePlans, sourceCandidates } from '../src/content/sourceMap.ts';

test('economics links each exercise to its relevant source and labels illustrative numbers', () => {
 const w=economicsPackage();
 const question=(suffix)=>w.drafts.find(d=>d.id.endsWith(suffix));
 assert.match(question('quiz-3').prompt,/Normal/);
 assert.match(question('quiz-1').prompt,/Diğer koşullar sabitken/);
 assert.match(question('quiz-7').source.location,/dezenflasyon/);
 assert.match(question('quiz-9').source.location,/Neden/);
 assert.match(question('quiz-1').source.location,/arz%2Btalep/);
 assert.equal(question('compass-5').answer,'20 TL ve 60 birim');
 assert.equal(question('compass-6').answer,String((250/200-1)*100));
 assert.match(question('compass-5').prompt,/Varsayımsal/);
 assert.match(question('compass-6').prompt,/varsayımsal/);
 assert.equal(w.drafts.filter(d=>/Arz ve Talep/.test(d.sourceReference)).length,30);
});

test('history retains event chronology and distinguishes intended from actual representation', () => {
 const w=historyPackage();
 const question=(suffix)=>w.drafts.find(d=>d.id.endsWith(suffix));
 assert.equal(question('quiz-3').answer,'22 Haziran 1919');
 assert.equal(question('quiz-9').answer,'4 Eylül 1919');
 assert.equal(question('trueFalse-9').answer,'false');
 assert.equal(question('compass-1').answer,'III – II – I');
 assert.equal(question('compass-8').answer,'Temsil Heyeti');
 assert.match(question('quiz-9').source.location,/atam.gov.tr/);
 assert.match(question('quiz-3').source.location,/ata.msb.gov.tr/);
});

test('population facts preserve the reference year; ratios use the correct denominator', () => {
 const w=populationPackage();
 const question=(suffix)=>w.drafts.find(d=>d.id.endsWith(suffix));
 assert.match(w.summary,/31 Aralık 2025/);
 assert.match(w.summary,/9 Şubat 2026/);
 assert.match(w.summary,/API tam metin erişimi tamamlanamadı/);
 assert.equal(question('quiz-1').answer,'31 Aralık 2025');
 assert.equal(question('quiz-2').answer,'86.092.168');
 assert.equal(question('trueFalse-5').answer,'true');
 assert.equal(question('compass-2').answer,(86092168-427224).toLocaleString('tr-TR'));
 assert.equal(question('compass-3').answer,String(300000/2000));
 assert.equal(question('compass-4').answer,String([12,25,8,60,35].sort((a,b)=>a-b)[2]));
 assert.equal(question('compass-6').answer,String(200/500*100));
 assert.equal(question('compass-7').answer,String(150/600*100));
 assert.equal(question('compass-8').answer,String((300+200)/1000*100));
 assert.equal(question('compass-9').answer,String(600/200));
 for(const suffix of ['compass-3','compass-4','compass-6','compass-7','compass-8','compass-9']) assert.match(question(suffix).prompt,/Varsayımsal/);
 for(const mode of ['quiz','fillBlank','flashcard','compass']) {
  for(const d of w.drafts.filter(d=>d.productionMode===mode && /86\.092\.168|427\.224|68,5|11,1|112/.test(d.prompt+' '+d.answer))) assert.match(d.prompt,/2025|2026|önceki yıl/,d.id);
 }
});

test('roadmap limits new ready topics and preserves the direct-bulletin review requirement', () => {
 assert.equal(topicSourcePlans.find(t=>t.id==='e01').readiness,'ready');
 assert.equal(topicSourcePlans.find(t=>t.id==='e02').readiness,'ready');
 assert.equal(topicSourcePlans.find(t=>t.id==='i01').readiness,'ready');
 assert.equal(topicSourcePlans.find(t=>t.id==='t01').readiness,'needs_review');
 assert.match(topicSourcePlans.find(t=>t.id==='e01').scope,/ikinci kez/);
 assert.match(sourceCandidates.find(s=>s.id==='tuik').evidence,/doğrudan bülten karşılaştırması bekler/);
 assert.equal(topicSourcePlans.find(t=>t.id==='i02').readiness,'needs_source');
});

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { incomePackage, incomeSpec } from '../src/content/national-income.ts';
import { westernPackage, westernSpec } from '../src/content/western-front.ts';
import { urbanPackage, urbanSpec } from '../src/content/urban-development.ts';
import { economicsPackage } from '../src/content/economics-foundations.ts';
import { tradePackage } from '../src/content/trade-exchange.ts';
import { historyPackage } from '../src/content/national-struggle.ts';
import { historyStatePackage } from '../src/content/national-struggle-state.ts';
import { populationPackage } from '../src/content/population-indicators.ts';
import { migrationLaborPackage } from '../src/content/migration-labor.ts';
import { productionModes } from '../src/productionTypes.ts';
import { sourceCandidates, topicSourcePlans } from '../src/content/sourceMap.ts';

const row = (build, mode, index) => build().drafts.find(d => d.id.endsWith(`-${mode}-${index}`));

test('income calculations preserve value added, net product taxes, price effects and midyear population', () => {
 assert.equal(row(incomePackage,'quiz',2).answer,String(900-350));
 assert.equal(row(incomePackage,'quiz',3).answer,String(800+100-20));
 assert.equal(row(incomePackage,'quiz',6).answer,String(500+150+200+100-120));
 assert.equal(row(incomePackage,'quiz',9).answer,String(1500/(125/100)));
 assert.equal(row(incomePackage,'fillBlank',2).answer,String(600-240));
 assert.equal(row(incomePackage,'fillBlank',6).answer,String(400+120+100+80-60));
 assert.equal(row(incomePackage,'fillBlank',7).answer,String(100*15));
 assert.equal(row(incomePackage,'fillBlank',9).answer,String(1800/1200*100));
 assert.equal(row(incomePackage,'compass',2).answer,String(120+(200-120)+(350-200)));
 assert.equal(row(incomePackage,'compass',3).answer,`${300+500+120-40} milyon TL`);
 assert.equal(row(incomePackage,'compass',6).answer,`${600+200+150+180-130} milyar TL`);
 assert.equal(row(incomePackage,'compass',7).answer,'Yüzde 32 ve yüzde 10');
 assert.ok(Math.abs((110*12/(100*10)-1)*100-32)<1e-10);
 assert.ok(Math.abs((110/100-1)*100-10)<1e-10);
 assert.equal(row(incomePackage,'compass',9).answer,'120 ve yüzde 20');
 assert.equal(row(incomePackage,'compass',10).answer,String(600e9/20e6));
 assert.match(row(incomePackage,'compass',10).prompt,/yıl sonu kayıtlı nüfus 24/);
 assert.equal(row(incomePackage,'trueFalse',8).answer,'false');
 assert.match(incomeSpec.sections.capita.text,/yıl ortası yerleşik/);
 assert.match(incomeSpec.reviewNote,/görsel sayfa kontrolü tamamlanamadı/);
 assert.match(incomeSpec.reviewNote,/varsayımsaldır/);
});

test('western front separates initial authority, later title, defense and offensive chronology', () => {
 assert.equal(row(westernPackage,'quiz',3).answer,'Sakarya Nehri’nin doğusu');
 assert.equal(row(westernPackage,'quiz',4).answer,'Türkiye Büyük Millet Meclisi');
 assert.equal(row(westernPackage,'quiz',7).answer,'Sakarya');
 assert.equal(row(westernPackage,'fillBlank',4).answer,'üç');
 assert.equal(row(westernPackage,'fillBlank',5).answer,'Ağustos');
 assert.equal(row(westernPackage,'fillBlank',6).answer,'22');
 assert.equal(row(westernPackage,'fillBlank',8).answer,'Kocatepe');
 assert.equal(row(westernPackage,'fillBlank',9).answer,'30');
 assert.equal(row(westernPackage,'trueFalse',4).answer,'false');
 assert.equal(row(westernPackage,'trueFalse',7).answer,'false');
 assert.equal(row(westernPackage,'compass',2).answer,'I – III – II');
 assert.equal(row(westernPackage,'compass',9).answer,'I – II – III');
 assert.match(westernSpec.sections.command.text,/5 Ağustos 1921/);
 assert.match(westernSpec.sections.requisition.text,/7–8 Ağustos 1921/);
 assert.match(westernSpec.sections.rank.text,/19 Eylül 1921/);
 assert.match(westernSpec.reviewNote,/Bütün cepheler ve Cumhuriyet inkılapları tamamlanmış değildir/);
});

test('urban thresholds distinguish equality, spatial units, density ratios and target years', () => {
 assert.equal(row(urbanPackage,'quiz',3).answer,'1 km²');
 assert.equal(row(urbanPackage,'quiz',4).answer,'En az yüzde 50');
 assert.equal(row(urbanPackage,'quiz',6).answer,'2024–2028');
 assert.equal(row(urbanPackage,'fillBlank',5).answer,String(100000/500000*100));
 assert.equal(row(urbanPackage,'fillBlank',9).answer,'dokuz');
 assert.equal(row(urbanPackage,'recall',4).answer,'Orta yoğun kent.');
 assert.equal(row(urbanPackage,'recall',5).answer,`${60/20} kat.`);
 assert.equal(row(urbanPackage,'compass',4).answer,'Yoğun kent; kır; orta yoğun kent');
 assert.equal(row(urbanPackage,'compass',5).answer,String(70/10));
 assert.equal(row(urbanPackage,'trueFalse',1).answer,'false');
 assert.equal(row(urbanPackage,'trueFalse',4).answer,'false');
 assert.equal(row(urbanPackage,'trueFalse',9).answer,'false');
 assert.equal(row(urbanPackage,'compass',10).answer,'2026 değeri bilinir; 2028 hedefinin gerçekleşmesi henüz belirlenemez.');
 assert.match(urbanSpec.reviewNote,/Doğrudan TÜİK metaveri karşılaştırması bekler/);
 assert.match(urbanSpec.reviewNote,/tam plan madde\/sayfa incelemesi yapılmış sayılmaz/);
});

test('three expanded courses contain 180 drafts and 30 per mode; source scopes stay bounded', () => {
 for(const builds of [[economicsPackage,tradePackage,incomePackage],[historyPackage,historyStatePackage,westernPackage],[populationPackage,migrationLaborPackage,urbanPackage]]) {
  const drafts=builds.flatMap(build=>build().drafts);
  assert.equal(drafts.length,180);
  assert.equal(new Set(drafts.map(d=>d.id)).size,180);
  assert.ok(drafts.every(d=>d.status==='draft'));
  for(const mode of Object.keys(productionModes)) assert.equal(drafts.filter(d=>d.productionMode===mode).length,30);
 }
 assert.equal(urbanPackage().drafts.filter(d=>d.sourceReference.startsWith('TÜİK')).length,30);
 assert.equal(urbanPackage().drafts.filter(d=>d.sourceReference.startsWith('OKA')).length,30);
 assert.equal(topicSourcePlans.find(t=>t.id==='t02').readiness,'needs_review');
 assert.equal(topicSourcePlans.find(t=>t.id==='e03').readiness,'needs_review');
 assert.equal(topicSourcePlans.find(t=>t.id==='i02').readiness,'needs_source');
 assert.match(sourceCandidates.find(s=>s.id==='incomeMethods').evidence,/görsel kontrolü tamamlanamadı/);
 assert.match(sourceCandidates.find(s=>s.id==='okaPlans').evidence,/tam plan bölümü\/sayfası okunmuş sayılmaz/);
});

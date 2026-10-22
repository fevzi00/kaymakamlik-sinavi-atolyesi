import { test } from 'node:test';
import assert from 'node:assert/strict';
import { tradePackage, tradeSpec } from '../src/content/trade-exchange.ts';
import { historyStatePackage, historyStateSpec } from '../src/content/national-struggle-state.ts';
import { migrationLaborPackage, migrationLaborSpec } from '../src/content/migration-labor.ts';
import { economicsPackage } from '../src/content/economics-foundations.ts';
import { historyPackage } from '../src/content/national-struggle.ts';
import { populationPackage } from '../src/content/population-indicators.ts';

const row = (build, mode, index) => build().drafts.find(d => d.id.endsWith(`-${mode}-${index}`));
test('trade calculations preserve direction, units and reciprocal percentage asymmetry', () => {
 assert.equal(row(tradePackage,'quiz',4).answer,'30 milyar dolar açık');
 assert.equal(row(tradePackage,'quiz',5).answer,'Açık 10 milyar dolar artmıştır.');
 assert.equal(row(tradePackage,'fillBlank',5).answer,String(60/80*100));
 assert.equal(row(tradePackage,'quiz',7).answer,String(200*25));
 assert.equal(row(tradePackage,'fillBlank',7).answer,String(800/40));
 assert.match(row(tradePackage,'compass',7).answer,new RegExp(String(1000*(36-30))));
 assert.equal(row(tradePackage,'compass',8).answer,'Yüzde 25 artış; yüzde 20 azalış');
 assert.equal((25-20)/20*100,25);
 assert.ok(Math.abs((1/20-1/25)/(1/20)*100-20)<1e-10);
 assert.match(row(tradePackage,'compass',4).answer,/cari denge için diğer kalemler/);
 assert.match(tradeSpec.reviewNote,/varsayımsal/);
});

test('history separates date roles, 1921 parties and armistice from peace', () => {
 assert.equal(row(historyStatePackage,'trueFalse',1).answer,'false');
 assert.equal(row(historyStatePackage,'quiz',6).answer,'Sovyet Rusya');
 assert.equal(row(historyStatePackage,'quiz',7).answer,'Gürcistan, Ermenistan ve Azerbaycan');
 assert.equal(row(historyStatePackage,'compass',8).answer,'I – III – II');
 assert.equal(row(historyStatePackage,'fillBlank',9).answer,'ateşkes');
 assert.equal(row(historyStatePackage,'fillBlank',10).answer,'24 Temmuz 1923');
 assert.equal(row(historyStatePackage,'compass',10).answer,'I ve II');
 assert.equal(row(historyStatePackage,'trueFalse',9).answer,'false');
 assert.match(historyStateSpec.sections.misak.text,/28 Ocak 1920/);
 assert.match(historyStateSpec.sections.misak.text,/17 Şubat 1920/);
});

test('migration and labor denominators, scope and active-search exclusions are explicit', () => {
 assert.equal(Number(row(migrationLaborPackage,'quiz',3).answer.replace('−','-')),18000-23000);
 assert.equal(row(migrationLaborPackage,'fillBlank',4).answer,String(4000/(102000-0.5*4000)*1000));
 assert.equal(row(migrationLaborPackage,'compass',4).answer,String(4000/(202000-0.5*4000)*1000));
 assert.equal(row(migrationLaborPackage,'quiz',6).answer,'15 ve daha yukarı yaş');
 assert.equal(row(migrationLaborPackage,'quiz',10).answer,String(3000/(27000+3000)*100));
 assert.equal(row(migrationLaborPackage,'fillBlank',10).answer,String((27000+3000)/50000*100));
 assert.match(row(migrationLaborPackage,'compass',8).answer,/standart işsiz değildir/);
 assert.match(row(migrationLaborPackage,'compass',10).answer,/İstihdam sayısı ve katılım oranı da düşmüştür/);
 assert.match(migrationLaborSpec.reviewNote,/doğrudan portal metaverisiyle karşılaştırma bekler/);
 assert.match(migrationLaborSpec.sections.records.text,/İç Göç 2024/);
 assert.match(migrationLaborSpec.sections.unemployed.text,/üç ay/);
});

test('the previous two-package groups retain 120 draft activities each, not approved counts', () => {
 for (const pair of [[economicsPackage,tradePackage],[historyPackage,historyStatePackage],[populationPackage,migrationLaborPackage]]) {
  const drafts=pair.flatMap(build=>build().drafts);
  assert.equal(drafts.length,120);
  assert.ok(drafts.every(d=>d.status==='draft'));
  assert.equal(new Set(drafts.map(d=>d.id)).size,120);
  assert.equal(drafts.filter(d=>d.productionMode==='quiz').length,20);
 }
});

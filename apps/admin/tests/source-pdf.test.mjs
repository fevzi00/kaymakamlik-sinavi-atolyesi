import test from 'node:test';
import assert from 'node:assert/strict';
import {sourcePdfId} from '../server/sourcePdfService.mjs';
import {suppliedSourceLink} from '../src/content/source-expansion/sourceLinks.ts';

test('PDF routes accept only six exact registered identities, never arbitrary paths',()=>{
 assert.equal(sourcePdfId('/__workshop/source-pdf/history'),'history');
 for(const url of ['/__workshop/source-pdf/../../secret','/__workshop/source-pdf/C:/secret.pdf','/__workshop/source-pdf/history?path=secret','/__workshop/source-pdf/%2e%2e','/__workshop/source-pdf/unknown'])assert.equal(sourcePdfId(url),null);
});
test('review links retain physical PDF page references without injecting URLs',()=>{
 assert.equal(suppliedSourceLink('İNKILAP-TARİHİ-VE-ATATÜRK-İLKELERİ.pdf','PDF s.59–60'),'/__workshop/source-pdf/history#page=59');
 assert.equal(suppliedSourceLink('İNSAN-HAKLARI.pdf','PDF s.25–28; AİHS m.35'),'/__workshop/source-pdf/human-rights#page=25');
 assert.equal(suppliedSourceLink('Başka dosya','PDF s.1'),undefined);
 assert.equal(suppliedSourceLink('İNSAN-HAKLARI.pdf','https://external.invalid'),'/__workshop/source-pdf/human-rights');
});

test('mixed packages open only the explicitly cited registered PDF, not unrelated statutory sections',()=>{
 assert.equal(suppliedSourceLink('İdari sözleşmeler: karşılaştırma','PDF s.38–40 · 1062935086-I-dare-Hukuku-2026.pdf'),'/__workshop/source-pdf/administrative-2026#page=38');
 assert.equal(suppliedSourceLink('İdari sözleşmeler: karşılaştırma','Anayasa m.125'),undefined);
 assert.equal(suppliedSourceLink('İdari sözleşmeler: karşılaştırma','PDF s.9 · C:/secret.pdf'),undefined);
});

test('final local source opens its registered PDF physical page without accepting arbitrary local or external paths',()=>{
 const name='1062935086-I-dare-Hukuku-2026.pdf',ref='5393 m.22 · PDF fiziksel s.126–127';
 assert.equal(suppliedSourceLink('2026 İdare Hukuku notları',ref,`C:/Users/pc/Desktop/KAYMAKAMLIK/${name} · ${ref}`),'/__workshop/source-pdf/administrative-2026#page=126');
 assert.equal(suppliedSourceLink('Başka dosya',ref,`C:/secret/${name}`),undefined);
 assert.equal(suppliedSourceLink('Başka dosya',ref,`https://external.invalid/${name}`),undefined);
 assert.equal(suppliedSourceLink('Karışık paket','Anayasa m.108','https://www.csgb.gov.tr/Media/smle4xok/t%C3%BCrkiye-cumhuriyeti-anayasas%C4%B1.pdf'),undefined);
});

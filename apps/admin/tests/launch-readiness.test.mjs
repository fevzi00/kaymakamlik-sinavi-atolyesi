import test from 'node:test';
import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {contentReadiness,checksumValid,hasBlankChoices,modes} from '../../../scripts/launch-readiness.mjs';
import {canonicalJson} from '../src/mobilePublication.ts';
const course='Anayasa Hukuku';
const item=(mode,level,options=[])=>({payload:{subject:course,production_mode:mode,difficulty:level,
 ...(mode==='fillBlank'?{blanks:[{answers:['A']}],distractors:options}:{options})}});
test('release audit counts only shipped authored modes and does not manufacture missing workshop levels',()=>{
 const items=modes.map(m=>item(m,2,m==='fillBlank'?['A','B']:[])),before=structuredClone(items);
 const result=contentReadiness(items),r=result.find(r=>r.course===course);
 assert.equal(r.total,6);assert.equal(r.workshopLevels[1].hasSixAuthoredModes,true);
 assert.deepEqual(r.workshopLevels[0].missing,modes);
 assert.deepEqual(result.find(r=>r.course==='Demokratikleşme ve İnsan Hakları').workshopLevels[1].missing,modes);
 assert.deepEqual(items,before);
});
test('release audit cannot treat a blank without alternatives as workshop-ready or cross difficulty boundaries',()=>{
 const items=modes.map(m=>item(m,1));items.push(item('fillBlank',2,['A','B']));
 assert.deepEqual(contentReadiness(items)[0].workshopLevels[0].missing,['fillBlank']);
 assert.equal(hasBlankChoices({blanks:[{answers:['İDARE','Yönetim']}],distractors:[' idare ','YÖNETİM']}),false);
 assert.equal(hasBlankChoices({blanks:[{answers:['İDARE']}],distractors:['Hükümet']}),true);
});
test('release audit verifies checksum and detects payload tampering',()=>{
 const body={format:'fixture',items:[item('quiz',2)]};
 const pack={...body,checksum:createHash('sha256').update(canonicalJson(body)).digest('hex')};
 assert.equal(checksumValid(pack),true);pack.items[0].payload.difficulty=3;assert.equal(checksumValid(pack),false);
});

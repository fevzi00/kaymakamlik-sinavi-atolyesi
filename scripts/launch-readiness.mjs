// Read-only: inspects shipped authored content, never approves or changes it.
import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';
import {pathToFileURL} from 'node:url';
import {canonicalJson} from '../apps/admin/src/mobilePublication.ts';

export const modes=['quiz','trueFalse','fillBlank','flashcard','recall','compass'];
export const courses=['Anayasa Hukuku','İdare Hukuku','Türkiye’nin İdari Yapısı',
 'Türkiye’de Mahalli İdareler','Ekonomi','Atatürk İlkeleri ve İnkılap Tarihi',
 'Türkiye’nin Sosyo-Ekonomik Yapısı','Demokratikleşme ve İnsan Hakları'];
// Mirror SessionBuilder.blankChoices: correct answer + distinct authored distractors.
export function hasBlankChoices(payload){
 const answers=payload.blanks?.[0]?.answers;
 if(!Array.isArray(answers)||typeof answers[0]!=='string'||!answers[0].trim())return false;
 const key=s=>s.trim().replaceAll('İ','i').replaceAll('I','ı').toLowerCase();
 const valid=new Set(answers.filter(s=>typeof s==='string').map(key));
 return [payload.options,payload.distractors].some(raw=>Array.isArray(raw)&&raw.some(s=>
  typeof s==='string'&&s.trim()&&!valid.has(key(s))));
}
export function contentReadiness(items){
 return courses.map(course=>{
  const pool=items.filter(i=>i.payload.subject===course);
  const counts=Object.fromEntries(modes.map(m=>[m,pool.filter(i=>i.payload.production_mode===m).length]));
  const levels=[1,2,3].map(level=>{
   const missing=modes.filter(mode=>!pool.some(i=>i.payload.difficulty===level&&i.payload.production_mode===mode&&
    (mode!=='fillBlank'||hasBlankChoices(i.payload))));
   const mosaicQuotas={quiz:6,trueFalse:6,fillBlank:6,compass:2};
   const mosaicShortages=Object.entries(mosaicQuotas).flatMap(([mode,required])=>{
    const available=pool.filter(i=>i.payload.difficulty===level&&i.payload.production_mode===mode&&
      (mode!=='fillBlank'||hasBlankChoices(i.payload))).length;
    return available<required?[{mode,required,available}]:[];
   });
   return {level,missing,hasSixAuthoredModes:missing.length===0,
    mosaicShortages,hasTwentyQuestionMosaic:mosaicShortages.length===0};
  });
  return {course,total:pool.length,modes:counts,workshopLevels:levels};
 });
}
export function checksumValid(pack){
 const {checksum,...body}=pack;
 return checksum===createHash('sha256').update(canonicalJson(body)).digest('hex');
}
if(process.argv[1]&&import.meta.url===pathToFileURL(process.argv[1]).href){
 const bank=JSON.parse(readFileSync('.local/admin-library/library.json','utf8'));
 const mobile=JSON.parse(readFileSync('apps/kaymakam_app/assets/content/approved-kaymakam.json','utf8'));
 const all=Object.values(bank.workspaces).flatMap(w=>w.drafts.filter(d=>!d.archived));
 const gradle=readFileSync('apps/kaymakam_app/android/app/build.gradle.kts','utf8');
 const mock=readFileSync('packages/exam_engine/lib/src/mock_blueprint.dart','utf8');
 const quotas=[...mock.matchAll(/MockSubjectQuota\(\s*'([^']+)'\s*,\s*'([^']+)'\s*,\s*(\d+)\s*,?\s*\)/gu)]
  .map(m=>({subject:m[1],questions:Number(m[3]),topicDistributionApproved:false}));
 const checksumOk=checksumValid(mobile);
 console.log(JSON.stringify({at:new Date().toISOString(),readOnly:true,
  scope:'Yalnız dosyadaki onaylı mobil paket; eski demo havuzu sayılmaz. Altı bağımsız mod ve 20 soruluk Mozaik kotası ayrı ölçülür; dil/uzman onayı değildir.',
  bank:{revision:bank.revision,active:all.length,approved:all.filter(d=>d.status==='approved').length,
   draft:all.filter(d=>d.status==='draft').length},
  mobile:{version:mobile.version,total:mobile.items.length,checksumOk,courses:contentReadiness(mobile.items)},
  mockBlueprints:{quotas,total:quotas.reduce((n,q)=>n+q.questions,0),
   note:'Kaynak kodundaki boş alt konu kotaları: soru sayısının artması dağılım onayı yerine geçmez.'},
  android:{exampleApplicationId:/applicationId\s*=\s*"com\.example\./u.test(gradle),
   releaseUsesDebugSigning:/signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)/u.test(gradle)},
  notAssessed:['Mağaza hesabı ve gerçek imza','Ödeme/abonelik entegrasyonu','Gizlilik ve içerik kullanım hakları','iOS derlemesi','Gerçek cihaz kabul testi','Her alt kazanımın yeterli soru derinliği']},null,2));
 if(!checksumOk)process.exitCode=1;
}

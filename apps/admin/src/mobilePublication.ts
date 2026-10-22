import {validateLibrary} from './library/library.ts';
import type {Library,MobilePublication} from './library/library.ts';
import {reviewItems,reviewBlockers,currentReview} from './review.ts';
import type {ReviewItem} from './review.ts';
import {modeOf} from './production.ts';

export const mobilePackageFormat='mobile-content-package-v1';
export const mobilePackageMaxBytes=8*1024*1024;
export interface MobilePackageItem {id:string;object_type:'task';kind:string;payload:Record<string,unknown>}
export interface MobilePackage {
 format:typeof mobilePackageFormat; exam:'kaymakam'; package_id:string; version:number;
 created_at:string; mode:'snapshot'; items:MobilePackageItem[]; checksum:string;
}
/** Recursive sorted JSON, mirrored by Dart. Only JSON values are passed here. */
export function canonicalJson(value:unknown):string {
 if(Array.isArray(value)) return `[${value.map(canonicalJson).join(',')}]`;
 if(value!==null&&typeof value==='object') return `{${Object.keys(value).sort().map(k=>`${JSON.stringify(k)}:${canonicalJson((value as Record<string,unknown>)[k])}`).join(',')}}`;
 const result=JSON.stringify(value);if(result===undefined)throw new Error('JSON dışı değer.');return result;
}
export async function packageChecksum(value:unknown):Promise<string> {
 const digest=await crypto.subtle.digest('SHA-256',new TextEncoder().encode(canonicalJson(value)));
 return Array.from(new Uint8Array(digest),b=>b.toString(16).padStart(2,'0')).join('');
}
export function mobileCandidates(library:Library):ReviewItem[] {
 return reviewItems(library).filter(i=>i.draft.status==='approved');
}
export function mobileBlockers(item:ReviewItem,peers:ReviewItem[]):string[] {
 const d=item.draft;
 const errors=reviewBlockers(d,peers.map(i=>i.draft));
 if(d.status!=='approved'||d.archived)errors.push('Aktif editör onayı gerekli.');
 if(d.editorialReview&&!currentReview(d))errors.push('Onaydan sonra içerik değişmiş; yeniden onayla.');
 const checked=Date.parse(d.source.checkedAt);
 if(!/^\d{4}-\d{2}-\d{2}$/.test(d.source.checkedAt)||!Number.isFinite(checked)||new Date(checked).toISOString().slice(0,10)!==d.source.checkedAt)errors.push('Kaynak kontrol tarihi geçerli YYYY-MM-DD olmalı.');
 if([item.course,item.topic,item.subtopic].some(s=>!s.trim()||s.length>150))errors.push('Ders ve konu adları 1–150 karakter olmalı.');
 if(item.workspaceId.length>300)errors.push('Alt konu kimliği en fazla 300 karakter olmalı.');
 if(!d.id.trim()||d.id.length>300)errors.push('Soru kimliği 1–300 karakter olmalı.');
 if([d.prompt,d.answer,d.explanation].some(s=>s.length>20000))errors.push('Soru, cevap ve açıklama en fazla 20000 karakter olmalı.');
 if(d.options.some(s=>s.length>20000))errors.push('Seçenek en fazla 20000 karakter olmalı.');
 if([d.source.title,d.source.location,d.learningObjective??'',d.sourceReference??''].some(s=>s.length>2000))errors.push('Kaynak ve kazanım alanları en fazla 2000 karakter olmalı.');
 return [...new Set(errors)];
}
function mobileItem(item:ReviewItem,packageId:string,library:Library):MobilePackageItem {
 const d=item.draft;const mode=modeOf(d);
 const subtopicNode=library.nodes.find(n=>n.id===item.workspaceId)!;
 const topicNode=library.nodes.find(n=>n.id===subtopicNode.parentId)!;
 if([subtopicNode.id,topicNode.id,topicNode.parentId!].some(id=>id.length>300))throw new Error('Ders ve konu kimlikleri en fazla 300 karakter olmalı.');
 const p:Record<string,unknown>={
  subject:item.course,course_id:topicNode.parentId,topic:item.topic,topic_id:subtopicNode.parentId,
  subtopic:item.subtopic,subtopic_id:item.workspaceId,access:item.workspace.access,
  production_mode:mode,difficulty:d.difficulty,explanation:d.explanation,
  learning_objective:d.learningObjective,source_reference:d.sourceReference,
  source:{title:d.source.title,location:d.source.location,checked_at:d.source.checkedAt},
 };
 switch(d.kind){
  case 'single_choice':p.stem=d.prompt;p.options=d.options.map((text,i)=>({key:String.fromCharCode(65+i),text}));p.correct=String.fromCharCode(65+d.options.indexOf(d.answer));break;
  case 'true_false':p.statement=d.prompt;p.is_true=d.answer==='true';break;
  case 'fill_blank':p.template=d.prompt;p.blanks=[{answers:[d.answer]}];p.distractors=d.options.filter(o=>o!==d.answer);break;
  case 'flashcard':p.front=d.prompt;p.back=d.answer;break;
 }
 return {id:`pub:${packageId}:${item.workspaceId}:${encodeURIComponent(d.id)}`,object_type:'task',kind:d.kind,payload:p};
}
export async function buildMobilePackage(library:Library,keys:string[],at=new Date().toISOString()):Promise<{package:MobilePackage;publication:MobilePublication}> {
 validateLibrary(library);
 if(!/^\d{4}-\d{2}-\d{2}T.*Z$/.test(at)||!Number.isFinite(Date.parse(at)))throw new Error('Geçersiz UTC paket tarihi.');
 if(!keys.length||keys.length>10000||new Set(keys).size!==keys.length)throw new Error('1–10000 farklı onaylı içerik seç.');
 const peers=reviewItems(library);const byKey=new Map(peers.map(i=>[i.key,i]));
 const chosen=keys.map(key=>{const i=byKey.get(key);if(!i)throw new Error('Seçilen soru silinmiş veya arşivlenmiş; seçimi yenile.');return i;});
 for(const item of chosen){const errors=mobileBlockers(item,peers);if(errors.length)throw new Error(`${item.draft.id}: ${errors.join(' ')}`);}
 const stems=chosen.map(i=>JSON.stringify([modeOf(i.draft),i.draft.prompt.normalize('NFC').toLocaleLowerCase('tr').replace(/\s+/gu,' ').trim()]));
 if(new Set(stems).size!==stems.length)throw new Error('Seçimde aynı modda yinelenen soru kökü var.');
 const packageId=library.mobilePublication?.packageId??`kaymakam-${crypto.randomUUID()}`;
 const version=(library.mobilePublication?.version??0)+1;
 if(!Number.isSafeInteger(version))throw new Error('Paket sürüm sınırı aşıldı.');
 const items=chosen.map(i=>mobileItem(i,packageId,library)).sort((a,b)=>a.id<b.id?-1:a.id>b.id?1:0);
 if(new Set(items.map(i=>i.id)).size!==items.length)throw new Error('Tekrarlanan mobil soru kimliği.');
 const body:Omit<MobilePackage,'checksum'>={format:mobilePackageFormat,exam:'kaymakam',package_id:packageId,version,created_at:at,mode:'snapshot',items};
 const pack={...body,checksum:await packageChecksum(body)};
 if(new TextEncoder().encode(JSON.stringify(pack,null,2)).length>mobilePackageMaxBytes)throw new Error('Paket en fazla 8 MB olabilir; daha az içerik seç.');
 return {package:pack,publication:{packageId,version,createdAt:at,selectedKeys:[...keys]}};
}
export function downloadMobilePackage(pack:MobilePackage) {
 const url=URL.createObjectURL(new Blob([JSON.stringify(pack,null,2)],{type:'application/json'}));
 const a=document.createElement('a');a.href=url;a.download=`${pack.package_id}-v${pack.version}.json`;a.click();
 setTimeout(()=>URL.revokeObjectURL(url),1000);
}

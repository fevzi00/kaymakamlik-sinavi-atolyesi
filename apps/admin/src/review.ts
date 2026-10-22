import { warnings } from './editorial.ts';
import type { Draft, Workspace } from './editorial.ts';
import type { Library } from './library/library.ts';
import { workspacePath, validateLibrary } from './library/library.ts';
import { productionWarnings, modeOf } from './production.ts';
import { stylePackageId, constitutionStyleRevision } from './content/constitution-style-revision.ts';
import { packageId } from './content/constitution.ts';

export interface ReviewItem { key:string; workspaceId:string; draft:Draft; workspace:Workspace; course:string; topic:string; subtopic:string }
export function reviewItems(library:Library):ReviewItem[] {
 return Object.entries(library.workspaces).filter(([id])=>id!==`${stylePackageId}-workspace`).flatMap(([workspaceId,workspace])=>workspace.drafts.filter(d=>!d.archived).map(draft=>({key:JSON.stringify([workspaceId,draft.id]),workspaceId,workspace,draft,...workspacePath(library,workspaceId)})));
}
export function contentSnapshot(d:Draft):string {
 return JSON.stringify([d.kind,d.prompt,d.answer,d.options,d.explanation,d.source,d.difficulty??null,d.productionMode??null,d.learningObjective??null,d.sourceReference??null]);
}
export function currentReview(d:Draft) { return d.editorialReview?.contentSnapshot===contentSnapshot(d)?d.editorialReview:undefined; }
/** Optional alternative wording, never a second question or an automatic approval. */
export function suggestedRevision(d:Draft):Draft|undefined {
 const match=d.id.match(new RegExp(`^${packageId}-(quiz|compass)-(\\d{3})$`));
 if(!match)return undefined;
 const replacement=constitutionStyleRevision().drafts.find(r=>r.id===`${stylePackageId}-${match[1]}-${Number(match[2])}`);
 if(!replacement)return undefined;
 const revised={...d,prompt:replacement.prompt,options:replacement.options,answer:replacement.answer,explanation:replacement.explanation,difficulty:replacement.difficulty,sourceReference:replacement.sourceReference,learningObjective:replacement.learningObjective};
 return contentSnapshot(revised)===contentSnapshot(d)?undefined:revised;
}
export function relevantEvidence(w:Workspace,d:Draft):string|undefined {
 if(d.sourceReference) {
  const heading=d.sourceReference+'\n';const at=w.source.text.indexOf(heading);
  if(at>=0){const end=w.source.text.indexOf('\n\n',at+heading.length);return w.source.text.slice(at+heading.length,end<0?undefined:end).trim();}
  const articles=d.sourceReference.match(/m\.(\d+(?:,\s*\d+)*)/);
  if(articles){const found=articles[1].split(/,\s*/).map(n=>{
   const marker=new RegExp(`(?:^|\\n)MADDE\\s+${n}\\s*[-–]`);const start=marker.exec(w.source.text)?.index;
   if(start===undefined)return '';const rest=w.source.text.slice(start).trimStart();const end=rest.indexOf('\nMADDE ',1);return rest.slice(0,end<0?undefined:end).trim();
  }).filter(Boolean);if(found.length)return found.join('\n\n');}
 }
 return undefined;
}
export function reviewBlockers(d:Draft, peers:Draft[]):string[] {
 const normalize=(s:string)=>s.normalize('NFC').toLocaleLowerCase('tr-TR').replace(/\s+/gu,' ').trim();
 const messages=[...warnings(d),...productionWarnings(d)];
 if(d.kind==='single_choice' && d.options.length!==5) messages.push('Çoktan seçmeli soru için beş seçenek gerekli.');
 if(d.kind==='fill_blank' && d.options.length!==4) messages.push('Boşluk doldurma için dört seçenek gerekli.');
 if(new Set(d.options.map(normalize)).size!==d.options.length) messages.push('Aynı anlama gelebilecek bire bir seçenek tekrarı var.');
 if(peers.some(p=>p.id!==d.id&&!p.archived&&p.kind===d.kind&&modeOf(p)===modeOf(d)&&normalize(p.prompt)===normalize(d.prompt))) messages.push('Aynı modda bire bir soru kökü tekrarı var; karşılaştır veya arşivle.');
 return [...new Set(messages)];
}
function assertCurrent(library:Library,item:ReviewItem) {
 const current=library.workspaces[item.workspaceId]?.drafts.find(d=>d.id===item.draft.id);
 if(!current||current.archived||contentSnapshot(current)!==contentSnapshot(item.draft)||JSON.stringify(current)!==JSON.stringify(item.draft)) throw new Error('Soru başka bir işlemde değişti. Yeniden aç; üzerine yazılmadı.');
 return current;
}
export function saveReview(library:Library, item:ReviewItem, edited:Draft, note:string, decision:'approved'|'review'|'draft', now=new Date().toISOString()):Library {
 const current=assertCurrent(library,item);
 if(edited.id!==current.id||edited.kind!==current.kind||edited.archived!==current.archived) throw new Error('Soru kimliği, türü veya arşiv durumu bu ekranda değiştirilemez.');
 const same=contentSnapshot(edited)===contentSnapshot(current);
 if(decision==='review'&&!note.trim()) throw new Error('Düzenlenmesi için göndermeden önce bir not yaz.');
 if(decision==='approved') {
  const blockers=reviewBlockers(edited,reviewItems(library).map(i=>i.draft));
  if(blockers.length) throw new Error(blockers.join(' '));
 }
 // A note-only save must not revoke the user's existing approval or correction request.
 const status=decision==='draft'&&same?current.status:decision;
 const review={checks:same?(currentReview(current)?.checks??[]):[],note,reviewedAt:decision==='approved'?now:status==='approved'?(currentReview(current)?.reviewedAt??''):'',contentSnapshot:contentSnapshot(edited)};
 const next=structuredClone(library);
 next.workspaces[item.workspaceId].drafts=next.workspaces[item.workspaceId].drafts.map(d=>d.id===current.id?{...edited,status,editorialReview:review}:d);
 return validateLibrary(next);
}
/** Recoverable deletion: archived questions cannot enter an export or the review queue. */
export function deleteReview(library:Library,item:ReviewItem,edited:Draft,note:string):Library {
 const next=saveReview(library,item,edited,note,'draft');
 next.workspaces[item.workspaceId].drafts=next.workspaces[item.workspaceId].drafts.map(d=>d.id===item.draft.id?{...d,archived:true}:d);
 return validateLibrary(next);
}
export function restoreReview(library:Library,workspaceId:string,deleted:Draft):Library {
 const current=library.workspaces[workspaceId]?.drafts.find(d=>d.id===deleted.id);
 if(!current?.archived||JSON.stringify(current)!==JSON.stringify(deleted)) throw new Error('Silinen kayıt başka bir işlemde değişti; üzerine yazılmadı.');
 const next=structuredClone(library);
 next.workspaces[workspaceId].drafts=next.workspaces[workspaceId].drafts.map(d=>d.id===deleted.id?{...d,archived:false}:d);
 return validateLibrary(next);
}

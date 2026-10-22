import {validateLibrary} from './library/library.ts';
import type {Library} from './library/library.ts';
import {reviewItems,contentSnapshot,currentReview} from './review.ts';
import {mobileBlockers} from './mobilePublication.ts';

/** Explicit human authorization only. No new content, invented checks or source dates. */
export function approveActiveForPublication(library:Library,authorization:string,at:string){
 if(!authorization.trim())throw new Error('Açık toplu onay kararı gerekli.');
 if(!/^\d{4}-\d{2}-\d{2}T.*Z$/u.test(at)||!Number.isFinite(Date.parse(at)))throw new Error('Geçerli onay tarihi gerekli.');
 validateLibrary(library);
 const next=structuredClone(library),changedKeys:string[]=[];
 for(const i of reviewItems(next)){
  const d=i.draft;
  if(d.status==='approved'&&(!d.editorialReview||currentReview(d)))continue;
  const previous=currentReview(d);
  d.status='approved';d.editorialReview={checks:previous?.checks??[],note:d.editorialReview?.note??'',
   reviewedAt:at,contentSnapshot:contentSnapshot(d)};
  changedKeys.push(i.key);
 }
 const peers=reviewItems(next),issues=peers.flatMap(i=>mobileBlockers(i,peers).map(message=>({id:i.draft.id,message})));
 if(issues.length)throw new Error(`Toplu işlem yapılmadı; teknik yayın engelleri: ${JSON.stringify(issues)}`);
 return {library:validateLibrary(next),changedKeys,total:peers.length};
}

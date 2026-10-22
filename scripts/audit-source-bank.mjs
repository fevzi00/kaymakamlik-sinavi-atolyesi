import {readFileSync} from 'node:fs';
import {preparedSourceSpecs} from '../apps/admin/src/content/sourceCatalog.ts';
import {buildAuthoredPackage} from '../apps/admin/src/content/authoredPackage.ts';
import {reviewBlockers} from '../apps/admin/src/review.ts';

const bank=JSON.parse(readFileSync('.local/admin-library/library.json','utf8'));
const mobile=JSON.parse(readFileSync('apps/kaymakam_app/assets/content/approved-kaymakam.json','utf8'));
const all=Object.values(bank.workspaces).flatMap(w=>w.drafts.filter(d=>!d.archived));
const scopes={};
for(const w of Object.values(bank.workspaces)) {
 const ds=w.drafts.filter(d=>!d.archived);
 if(!ds.length)continue;
 const counts=scopes[w.course]??={approved:0,draft:0,review:0,quiz:0,total:0};
 for(const d of ds){counts[d.status]++;counts.total++;if(d.productionMode==='quiz')counts.quiz++;}
}
const newDrafts=preparedSourceSpecs.flatMap(s=>buildAuthoredPackage(s).drafts);
const issues=newDrafts.flatMap(d=>reviewBlockers(d,all).map(message=>({id:d.id,message})));
const modes={};for(const d of newDrafts)modes[d.productionMode]=(modes[d.productionMode]??0)+1;
console.log(JSON.stringify({revision:bank.revision,active:all.length,archived:Object.values(bank.workspaces).flatMap(w=>w.drafts).filter(d=>d.archived).length,
 catalogSourcePacks:preparedSourceSpecs.length,catalogSourceActivities:newDrafts.length,catalogSourceModes:modes,
 installedSourceActivities:all.filter(d=>/^((pdf-20261013-)|(scope-20261013[bcd]-)|(final-20261013-))/u.test(d.id)).length,
 scopes,technicalIssues:issues,mobile:{version:mobile.version,total:mobile.items.length,checksum:mobile.checksum}},null,2));
if(issues.length)process.exitCode=1;

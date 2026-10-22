import { installAdministrationPackage, installConstitutionPackage, installRightsPackage, installAuthoredWorkspace } from './installPackage.ts';
import { preparedSourceSpecs } from './sourceCatalog.ts';
import { buildAuthoredPackage } from './authoredPackage.ts';
import type { AdministrationPackageKey } from './installPackage.ts';
import type { Library } from '../library/library.ts';
import { packageId } from './constitution.ts';
import { rightsPackageId } from './fundamental-rights.ts';
import { provincePackageId } from './provincial-administration.ts';
import { municipalPackageId } from './municipal-administration.ts';
import { foundationsSpec } from './administrative-foundations.ts';
import { legislatureSpec } from './legislature.ts';
import { oversightSpec } from './municipal-oversight.ts';
import { executiveSpec } from './executive.ts';
import { judiciarySpec } from './judiciary.ts';
import { specialProvinceSpec } from './special-provincial-administration.ts';
import { economicsSpec } from './economics-foundations.ts';
import { historySpec } from './national-struggle.ts';
import { populationSpec } from './population-indicators.ts';
import { tradeSpec } from './trade-exchange.ts';
import { historyStateSpec } from './national-struggle-state.ts';
import { migrationLaborSpec } from './migration-labor.ts';
import { incomeSpec } from './national-income.ts';
import { westernSpec } from './western-front.ts';
import { urbanSpec } from './urban-development.ts';
import { productionCostsSpec } from './production-costs.ts';

export const preparedCatalog = [
 ...preparedSourceSpecs.map(spec=>({id:spec.id,key:'sourceExpansion',label:`${spec.course} · ${spec.topic}`,count:Object.values(spec.rows).reduce((n,rows)=>n+rows.length,0)})),
 {id:packageId,label:'Anayasa · Genel esaslar',count:120,key:'constitution'},
 {id:rightsPackageId,label:'Anayasa · Temel haklar',count:30,key:'rights'},
 {id:provincePackageId,label:'İdari yapı · İl ve ilçe',count:36,key:'province'},
 {id:municipalPackageId,label:'Mahallî idareler · Belediye',count:36,key:'municipal'},
 ...([
  ['foundations',foundationsSpec],['legislature',legislatureSpec],['oversight',oversightSpec],
  ['executive',executiveSpec],['judiciary',judiciarySpec],['specialProvince',specialProvinceSpec],
  ['economics',economicsSpec],['history',historySpec],['population',populationSpec],
  ['trade',tradeSpec],['historyState',historyStateSpec],['migrationLabor',migrationLaborSpec],
  ['income',incomeSpec],['western',westernSpec],['urban',urbanSpec],['productionCosts',productionCostsSpec],
 ] as const).map(([key,spec])=>({id:spec.id,key,label:`${spec.course} · ${spec.topic}`,count:Object.values(spec.rows).reduce((n,rows)=>n+rows.length,0)})),
] as const;
export const preparedTotal=preparedCatalog.reduce((n,p)=>n+p.count,0);
/** Only explicit user action calls this. Existing packages, deletions and approvals remain untouched. */
export function installMissingPrepared(library:Library):Library {
 const selection=library.selectedId;
 let next=library;
 for(const p of preparedCatalog) {
  if(next.workspaces[`${p.id}-workspace`]) continue;
  if(p.key==='sourceExpansion') {
   const spec=preparedSourceSpecs.find(s=>s.id===p.id);
   if(!spec) throw new Error('Kaynaklı paket bulunamadı.');
   next=installAuthoredWorkspace(next,spec.id,buildAuthoredPackage(spec));
  } else next=p.key==='constitution'?installConstitutionPackage(next):p.key==='rights'?installRightsPackage(next):installAdministrationPackage(next,p.key as AdministrationPackageKey);
 }
 return {...next,selectedId:selection};
}

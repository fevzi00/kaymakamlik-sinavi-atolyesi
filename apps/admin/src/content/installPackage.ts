import { validateLibrary } from '../library/library.ts';
import type { Library } from '../library/library.ts';
import { constitutionProduction, packageId } from './constitution.ts';
import { constitutionStyleRevision, stylePackageId } from './constitution-style-revision.ts';
import type { Workspace } from '../editorial.ts';
import { fundamentalRightsPackage, rightsPackageId } from './fundamental-rights.ts';
import { provincialAdministrationPackage, provincePackageId } from './provincial-administration.ts';
import { municipalAdministrationPackage, municipalPackageId } from './municipal-administration.ts';
import { administrativeFoundationsPackage, foundationsSpec } from './administrative-foundations.ts';
import { legislaturePackage, legislatureSpec } from './legislature.ts';
import { municipalOversightPackage, oversightSpec } from './municipal-oversight.ts';
import { executivePackage, executiveSpec } from './executive.ts';
import { judiciaryPackage, judiciarySpec } from './judiciary.ts';
import { specialProvincePackage, specialProvinceSpec } from './special-provincial-administration.ts';
import { economicsPackage, economicsSpec } from './economics-foundations.ts';
import { historyPackage, historySpec } from './national-struggle.ts';
import { populationPackage, populationSpec } from './population-indicators.ts';
import { tradePackage, tradeSpec } from './trade-exchange.ts';
import { historyStatePackage, historyStateSpec } from './national-struggle-state.ts';
import { migrationLaborPackage, migrationLaborSpec } from './migration-labor.ts';
import { incomePackage, incomeSpec } from './national-income.ts';
import { westernPackage, westernSpec } from './western-front.ts';
import { urbanPackage, urbanSpec } from './urban-development.ts';
import { productionCostsPackage, productionCostsSpec } from './production-costs.ts';

export type AdministrationPackageKey = 'province' | 'municipal' | 'foundations' | 'legislature' | 'oversight' | 'executive' | 'judiciary' | 'specialProvince' | 'economics' | 'history' | 'population' | 'trade' | 'historyState' | 'migrationLabor' | 'income' | 'western' | 'urban' | 'productionCosts';
export function installAdministrationPackage(library: Library, key: AdministrationPackageKey): Library {
  switch (key) {
    case 'productionCosts': return install(library, productionCostsSpec.id, productionCostsPackage());
    case 'income': return install(library, incomeSpec.id, incomePackage());
    case 'western': return install(library, westernSpec.id, westernPackage());
    case 'urban': return install(library, urbanSpec.id, urbanPackage());
    case 'trade': return install(library, tradeSpec.id, tradePackage());
    case 'historyState': return install(library, historyStateSpec.id, historyStatePackage());
    case 'migrationLabor': return install(library, migrationLaborSpec.id, migrationLaborPackage());
    case 'economics': return install(library, economicsSpec.id, economicsPackage());
    case 'history': return install(library, historySpec.id, historyPackage());
    case 'population': return install(library, populationSpec.id, populationPackage());
    case 'executive': return install(library, executiveSpec.id, executivePackage());
    case 'judiciary': return install(library, judiciarySpec.id, judiciaryPackage());
    case 'specialProvince': return install(library, specialProvinceSpec.id, specialProvincePackage());
    case 'foundations': return install(library, foundationsSpec.id, administrativeFoundationsPackage());
    case 'legislature': return install(library, legislatureSpec.id, legislaturePackage());
    case 'oversight': return install(library, oversightSpec.id, municipalOversightPackage());
    case 'province': return install(library, provincePackageId, provincialAdministrationPackage());
    case 'municipal': return install(library, municipalPackageId, municipalAdministrationPackage());
    default: throw new Error('Bilinmeyen içerik paketi; mevcut veriler değiştirilmedi.');
  }
}

/** Additive and repeat-safe. Reopening never resets edits, archives or approvals. */
export function installConstitutionPackage(library: Library): Library {
  return install(library, packageId, constitutionProduction());
}
export function installStyleRevision(library: Library): Library {
  return install(library, stylePackageId, constitutionStyleRevision());
}
export function installRightsPackage(library: Library): Library {
  return install(library, rightsPackageId, fundamentalRightsPackage());
}
export function installAuthoredWorkspace(library: Library, id: string, w: Workspace): Library {
  const next = structuredClone(library);
  const subId = `${id}-workspace`;
  if (next.workspaces[subId]) {
    next.selectedId = subId;
    return validateLibrary(next);
  }
  if (next.nodes.some(n => n.id === subId)) throw new Error('Paket kimliği başka bir konu kaydıyla çakışıyor; mevcut veriler değiştirilmedi.');
  let course = next.nodes.find(n => n.kind === 'course' && n.title === w.course);
  if (!course) { course = { id: crypto.randomUUID(), parentId: null, kind: 'course', title: w.course }; next.nodes.push(course); }
  let topic = next.nodes.find(n => n.kind === 'topic' && n.parentId === course.id && n.title === w.topic);
  if (!topic) { topic = { id: crypto.randomUUID(), parentId: course.id, kind: 'topic', title: w.topic }; next.nodes.push(topic); }
  if (next.nodes.some(n => n.parentId === topic.id && n.title === w.subtopic)) throw new Error('Aynı adlı alt konu var. Yeni paketi eklemeden önce bu kaydın adını düzenle.');
  next.nodes.push({ id: subId, kind: 'subtopic', parentId: topic.id, title: w.subtopic });
  next.workspaces[subId] = w; next.links[subId] = []; next.selectedId = subId;
  return validateLibrary(next);
}
const install = installAuthoredWorkspace;

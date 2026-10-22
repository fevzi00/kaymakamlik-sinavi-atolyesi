import { validateLibrary } from './library.ts';
import type { Library } from './library.ts';
import { installMissingPrepared } from '../content/preparedCatalog.ts';

export function sameValue(a: unknown, b: unknown): boolean {
  const canonical = (v: unknown): unknown => Array.isArray(v) ? v.map(canonical) : v && typeof v === 'object'
    ? Object.fromEntries(Object.entries(v).sort(([a],[b])=>a.localeCompare(b)).map(([k,x])=>[k,canonical(x)])) : v;
  return JSON.stringify(canonical(a)) === JSON.stringify(canonical(b));
}

/** One-time migration only. Never let a pristine browser copy revoke an editor's decision. */
export function mergeBrowserLibrary(shared: Library, incoming: Library, baseline: Library): Library {
  const next = structuredClone(shared);
  const pristine = installMissingPrepared({schema:1,revision:0,selectedId:null,nodes:[],workspaces:{},recoveries:{},sources:[],links:{}});
  const conflicts: string[] = [];
  for (const [id, local] of Object.entries(incoming.workspaces)) {
    const target = next.workspaces[id];
    if (!target) {
      // Empty first-run placeholders have no questions or authored source to migrate.
      if (local.drafts.length || local.source.text || local.summary || local.concepts.length) conflicts.push(local.subtopic);
      continue;
    }
    const metadata = ({drafts: _drafts, ...rest}: typeof local) => rest;
    if (!sameValue(metadata(local),metadata(target)) &&
        !sameValue(metadata(local),baseline.workspaces[id] && metadata(baseline.workspaces[id])) &&
        !sameValue(metadata(local),pristine.workspaces[id] && metadata(pristine.workspaces[id]))) conflicts.push(`${local.subtopic} (konu bilgisi)`);
    for (const draft of local.drafts) {
      const at = target.drafts.findIndex(d=>d.id===draft.id);
      const current = target.drafts[at];
      const original = pristine.workspaces[id]?.drafts.find(d=>d.id===draft.id);
      const base = baseline.workspaces[id]?.drafts.find(d=>d.id===draft.id);
      if (sameValue(draft,current) || sameValue(draft,original) || sameValue(draft,base)) continue;
      if (current && sameValue(current,original)) target.drafts[at] = structuredClone(draft);
      else if (!current && !base) target.drafts.push(structuredClone(draft));
      else conflicts.push(draft.id);
    }
    // Physical removals cannot safely be inferred from an older browser's incomplete library.
    // Recoverable deletions (archived:true) are compared as full records above.
  }
  for (const source of incoming.sources) if (!shared.sources.some(s=>sameValue(s,source)) && !baseline.sources.some(s=>sameValue(s,source))) conflicts.push(`Kaynak: ${source.title}`);
  for (const [id,links] of Object.entries(incoming.links)) if (links.length && !sameValue(links,shared.links[id]) && !sameValue(links,baseline.links[id])) conflicts.push(`Kaynak bağlantısı: ${id}`);
  if (incoming.mobilePublication && !sameValue(incoming.mobilePublication,shared.mobilePublication) && !sameValue(incoming.mobilePublication,baseline.mobilePublication)) conflicts.push('Mobil aktarım sürümü');
  if (conflicts.length) throw new Error(`Tarayıcıdaki ${conflicts.length} kayıt ortak kopyayla farklı. İki kopya da korundu; üzerine yazılmadı. Çakışan kayıtlar: ${conflicts.slice(0,4).join(', ')}. Bu tarayıcıdaki yedeği indirip karşılaştırmalıyız.`);
  return validateLibrary(next);
}

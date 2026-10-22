import { emptyWorkspace, validateWorkspace, withStore } from '../editorial.ts';
import type { Source, Workspace } from '../editorial.ts';

export type NodeKind = 'course' | 'topic' | 'subtopic';
export interface CurriculumNode { id: string; parentId: string | null; kind: NodeKind; title: string }
export interface SourceSection { id: string; name: string; location: string; text: string }
export interface LibrarySource extends Source { id: string; sections: SourceSection[] }
export interface MobilePublication { packageId:string; version:number; createdAt:string; selectedKeys:string[] }
export interface Library {
  schema: 1; revision: number; selectedId: string | null; nodes: CurriculumNode[];
  workspaces: Record<string, Workspace>; recoveries: Record<string, Workspace>;
  sources: LibrarySource[]; links: Record<string, string[]>;
  mobilePublication?: MobilePublication;
}
const normalize = (s: string) => s.trim().normalize('NFC').toLocaleLowerCase('tr');
export function workspacePath(l: Library, id: string) {
  const sub = l.nodes.find(n => n.id === id && n.kind === 'subtopic');
  const topic = l.nodes.find(n => n.id === sub?.parentId);
  const course = l.nodes.find(n => n.id === topic?.parentId);
  if (!sub || !topic || !course) throw new Error('Alt konu yolu bulunamadı.');
  return { course: course.title, topic: topic.title, subtopic: sub.title };
}
export function migrateWorkspace(workspace: Workspace | null): Library {
  const w = workspace ? validateWorkspace(workspace) : emptyWorkspace();
  const [course, topic, subtopic] = [crypto.randomUUID(), crypto.randomUUID(), crypto.randomUUID()];
  return { schema: 1, revision: 0, selectedId: subtopic,
    nodes: [{ id: course, parentId: null, kind: 'course', title: w.course || 'İsimsiz ders' },
      { id: topic, parentId: course, kind: 'topic', title: w.topic || 'İsimsiz konu' },
      { id: subtopic, parentId: topic, kind: 'subtopic', title: w.subtopic || 'İsimsiz alt konu' }],
    workspaces: { [subtopic]: w }, recoveries: {}, sources: [], links: { [subtopic]: [] } };
}
export function addNode(l: Library, kind: NodeKind, parentId: string | null, title: string): Library {
  title = title.trim();
  if (!title || title.length > 150) throw new Error('Ad 1–150 karakter olmalı.');
  const parent = l.nodes.find(n => n.id === parentId);
  if ((kind === 'course' && parentId !== null) || (kind === 'topic' && parent?.kind !== 'course') || (kind === 'subtopic' && parent?.kind !== 'topic')) throw new Error('Ders → konu → alt konu sırasını koru.');
  if (l.nodes.some(n => n.parentId === parentId && normalize(n.title) === normalize(title))) throw new Error('Bu konumda aynı adlı kayıt var.');
  const next = structuredClone(l); const id = crypto.randomUUID();
  next.nodes.push({ id, kind, parentId, title });
  if (kind === 'subtopic') { next.workspaces[id] = { ...emptyWorkspace(), ...workspacePath(next, id) }; next.links[id] = []; }
  return next;
}
export function updateNode(l: Library, id: string, title: string, parentId: string | null): Library {
  const node = l.nodes.find(n => n.id === id); if (!node) throw new Error('Kayıt bulunamadı.');
  // Reuse placement/name validation without moving individual questions.
  addNode({ ...l, nodes: l.nodes.filter(n => n.id !== id) }, node.kind, parentId, title);
  const next = structuredClone(l);
  next.nodes = next.nodes.map(n => n.id === id ? { ...n, title: title.trim(), parentId } : n);
  for (const key of Object.keys(next.workspaces)) Object.assign(next.workspaces[key], workspacePath(next, key));
  return next;
}
export function descendants(l: Library, id: string): string[] {
  const ids = new Set([id]);
  for (let pass = 0; pass < 3; pass++) for (const n of l.nodes) if (n.parentId && ids.has(n.parentId)) ids.add(n.id);
  return [...ids];
}
export function deleteNode(l: Library, id: string): Library {
  if (!l.nodes.some(n => n.id === id)) throw new Error('Kayıt bulunamadı.');
  const ids = new Set(descendants(l, id)); const next = structuredClone(l);
  next.nodes = next.nodes.filter(n => !ids.has(n.id));
  for (const key of ids) { delete next.workspaces[key]; delete next.recoveries[key]; delete next.links[key]; }
  if (next.selectedId && ids.has(next.selectedId)) next.selectedId = null;
  return next;
}
export function composeSource(l: Library, sectionIds: string[]): Source {
  const parts = l.sources.flatMap(source => source.sections.filter(s => sectionIds.includes(s.id)).map(section => ({ source, section })));
  if (!parts.length) throw new Error('En az bir kaynak bölümü seç.');
  const dates = parts.map(p => p.source.checkedAt);
  return { title: [...new Set(parts.map(p => p.source.title))].join(' + '),
    location: parts.map(p => `${p.source.title} / ${p.section.name}: ${p.source.location} · ${p.section.location}`).join('\n'),
    checkedAt: dates.every(Boolean) ? [...dates].sort()[0] : '',
    text: parts.map(p => `KAYNAK: ${p.source.title}\nBÖLÜM: ${p.section.name}\nKONUM: ${p.section.location}\nKONTROL: ${p.source.checkedAt || 'Eksik'}\n${p.section.text}`).join('\n\n') };
}
const record = (x: unknown): x is Record<string, unknown> => !!x && typeof x === 'object' && !Array.isArray(x);
export function validateLibrary(value: unknown): Library {
  if (!record(value) || value.schema !== 1 || !Number.isSafeInteger(value.revision) || Number(value.revision) < 0 || !Array.isArray(value.nodes) || value.nodes.length > 2000 || !record(value.workspaces) || !record(value.recoveries) || !record(value.links) || !Array.isArray(value.sources)) throw new Error('Geçersiz kütüphane biçimi.');
  const ids = new Set<string>();
  for (const node of value.nodes) {
    if (!record(node) || typeof node.id !== 'string' || !/^[a-zA-Z0-9-]+$/.test(node.id) || ids.has(node.id) || typeof node.title !== 'string' || !node.title.trim() || !['course', 'topic', 'subtopic'].includes(String(node.kind)) || !(node.parentId === null || typeof node.parentId === 'string')) throw new Error('Geçersiz konu ağacı.');
    ids.add(node.id);
  }
  const l = value as unknown as Library;
  if(l.mobilePublication!==undefined) {
    const p=l.mobilePublication;
    if(!record(p)||typeof p.packageId!=='string'||!/^kaymakam-[a-z0-9-]{1,80}$/.test(p.packageId)||!Number.isSafeInteger(p.version)||p.version<1||typeof p.createdAt!=='string'||!/^\d{4}-\d{2}-\d{2}T/.test(p.createdAt)||!Number.isFinite(Date.parse(p.createdAt))||!Array.isArray(p.selectedKeys)||p.selectedKeys.length>10000||p.selectedKeys.some(k=>typeof k!=='string')||new Set(p.selectedKeys).size!==p.selectedKeys.length) throw new Error('Geçersiz mobil paket sürüm kaydı.');
  }
  const siblingNames = new Set<string>();
  for (const node of l.nodes) {
    const parent = l.nodes.find(n => n.id === node.parentId);
    if ((node.kind === 'course' && node.parentId !== null) || (node.kind === 'topic' && parent?.kind !== 'course') || (node.kind === 'subtopic' && parent?.kind !== 'topic')) throw new Error('Konu ağacı bağlantısı geçersiz.');
    const key = JSON.stringify([node.parentId, normalize(node.title)]);
    if (siblingNames.has(key)) throw new Error('Tekrarlanan konu adı.'); siblingNames.add(key);
  }
  const subIds = new Set(l.nodes.filter(n => n.kind === 'subtopic').map(n => n.id));
  if (l.selectedId !== null && !subIds.has(l.selectedId)) throw new Error('Seçili konu bulunamadı.');
  for (const id of subIds) if (!Object.hasOwn(l.workspaces, id) || !Object.hasOwn(l.links, id)) throw new Error('Konu verisi eksik.');
  for (const [id, w] of Object.entries(l.workspaces)) { if (!subIds.has(id)) throw new Error('Yetim çalışma alanı.'); validateWorkspace(w); }
  for (const [id, w] of Object.entries(l.recoveries)) { if (!subIds.has(id)) throw new Error('Yetim kurtarma kaydı.'); validateWorkspace(w); }
  const sourceIds = new Set<string>(); const sectionIds = new Set<string>();
  for (const source of l.sources) {
    if (!record(source) || !['id', 'title', 'location', 'checkedAt', 'text'].every(k => typeof source[k] === 'string') || !source.id || sourceIds.has(source.id) || !source.title.trim() || !Array.isArray(source.sections)) throw new Error('Geçersiz kaynak.');
    sourceIds.add(source.id);
    for (const s of source.sections) {
      if (!record(s) || !['id', 'name', 'location', 'text'].every(k => typeof s[k] === 'string') || !s.id || sectionIds.has(s.id) || !s.name.trim()) throw new Error('Geçersiz kaynak bölümü.');
      sectionIds.add(s.id);
    }
  }
  for (const [id, links] of Object.entries(l.links)) if (!subIds.has(id) || !Array.isArray(links) || new Set(links).size !== links.length || links.some(s => !sectionIds.has(s))) throw new Error('Geçersiz kaynak bağlantısı.');
  return structuredClone(l);
}
export async function loadLibrary(): Promise<Library> {
  const saved = await withStore('readonly', s => s.get('library-v1'));
  if (saved != null) return validateLibrary(saved);
  const old = await withStore('readonly', s => s.get('workspace'));
  const next = migrateWorkspace(old == null ? null : validateWorkspace(old));
  const recovery = await withStore('readonly', s => s.get('before-restore'));
  if (recovery != null && next.selectedId) next.recoveries[next.selectedId] = validateWorkspace(recovery);
  // Legacy data remains untouched for recovery. First writer wins initialization.
  let result = next;
  await withStore('readwrite', s => {
    const req = s.get('library-v1');
    req.onsuccess = () => { if (req.result == null) s.put(next, 'library-v1'); else result = req.result; };
    return req;
  });
  return validateLibrary(result);
}
export async function saveLibrary(next: Library, expectedRevision: number, preserve = false): Promise<Library> {
  const checked = validateLibrary(next); checked.revision = expectedRevision + 1;
  let conflict = false;
  await withStore('readwrite', s => {
    const req = s.get('library-v1');
    req.onsuccess = () => {
      if (req.result?.revision !== expectedRevision) { conflict = true; return; }
      if (preserve) {
        s.put(req.result, 'library-before-restore');
        // Restoring an older content backup must not rewind this publisher's versions.
        if(req.result.mobilePublication) checked.mobilePublication=structuredClone(req.result.mobilePublication);
      }
      s.put(checked, 'library-v1');
    };
    return req;
  });
  if (conflict) throw new Error('Kütüphane başka bir sekmede değişti. Yedeğini indir, sonra sayfayı yenile. Üzerine yazılmadı.');
  return checked;
}
export async function readLibraryRecovery(): Promise<Library | null> {
  const saved = await withStore('readonly', s => s.get('library-before-restore'));
  return saved == null ? null : validateLibrary(saved);
}

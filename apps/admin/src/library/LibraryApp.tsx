import { useEffect, useRef, useState } from 'react';
import { BookOpen, LibraryBig, Plus, FileText, CheckCheck, PackageCheck } from 'lucide-react';
import EditorialStudio from '../EditorialStudio';
import { addNode, deleteNode, descendants, updateNode, validateLibrary, workspacePath } from './library';
import { openSharedLibrary, refreshSharedLibrary, saveSharedLibrary, sharedRecovery, sharedEnabled, readOriginalBrowserLibrary } from './sharedClient';
import type { CurriculumNode, Library, LibrarySource, NodeKind } from './library';
import SourceManager from './SourceManager';
import '../studio.css';
import './library.css';
import PreparedContentCard, { StyleRevisionCard, RightsContentCard, AdministrationContentCards } from '../content/PreparedContentCard';
import { installConstitutionPackage, installStyleRevision, installRightsPackage, installAdministrationPackage } from '../content/installPackage';
import SourceRoadmap from '../content/SourceRoadmap';
import ReviewDesk from './ReviewDesk';
import PublicationDesk from './PublicationDesk';
import {buildMobilePackage} from '../mobilePublication';

export function downloadLibrary(library: Library) {
  const url = URL.createObjectURL(new Blob([JSON.stringify(library, null, 2)], { type: 'application/json' }));
  const a = document.createElement('a'); a.href = url; a.download = `kutuphane-${new Date().toISOString().replace(/[:.]/g, '-')}.json`; a.click();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}
export default function LibraryApp() {
  const [library, setLibrary] = useState<Library | null>(null);
  const latest = useRef<Library | null>(null); const queue = useRef<Promise<void>>(Promise.resolve());
  const [home, setHome] = useState(true); const [view, setView] = useState<'review' | 'topics' | 'sources' | 'publication' | 'backup'>('review');
  const [reviewVersion, setReviewVersion] = useState(0);
  const [message, setMessage] = useState(''); const [busy, setBusy] = useState(false);
  const [search, setSearch] = useState(''); const [editor, setEditor] = useState<{ id?: string; kind: NodeKind; parentId: string | null; title: string } | null>(null);
  const [sourceDirty, setSourceDirty] = useState(false);
  const [reviewDirty, setReviewDirty] = useState(false);
  const saving=useRef(false);
  const [syncMessage,setSyncMessage]=useState('');
  const [retry,setRetry]=useState(0);
  useEffect(() => { let live = true; openSharedLibrary().then(l => { if (live) { latest.current = l; setLibrary(l); setMessage(''); if (!l.selectedId) setHome(true); } }).catch(e => { if (live) setMessage(`Kütüphane açılamadı; mevcut veriler korunuyor. ${String(e)}`); }); return () => { live = false; }; }, [retry]);
  useEffect(()=>{
    // Never replace an editor with a pending note, source edit, publication selection or autosave.
    if(!sharedEnabled||!library||!home||view!=='review'||reviewDirty||sourceDirty||busy)return;
    let live=true;let fetching=false;
    async function refresh(){
      if(fetching||saving.current)return;fetching=true;
      const revision=latest.current?.revision;
      try{const next=await refreshSharedLibrary();
        if(live&&!saving.current&&latest.current?.revision===revision&&next){
          if(next.revision!==revision){latest.current=next;setLibrary(next);}
          setSyncMessage('');
        }
      }catch{if(live)setSyncMessage('Ortak bağlantı kesildi. Sunucuyu açık tut; kayıt yapmadan önce bağlantı yenilenmeli.');}
      finally{fetching=false;}
    }
    const timer=window.setInterval(()=>void refresh(),2500);
    window.addEventListener('focus',refresh);
    return()=>{live=false;window.clearInterval(timer);window.removeEventListener('focus',refresh);};
  },[!!library,home,view,reviewDirty,sourceDirty,busy]);
  async function commit(change: (old: Library) => Library, preserve = false) {
    const task = queue.current.then(async () => {
      const old = latest.current; if (!old) throw new Error('Kütüphane henüz açılmadı.');
      saving.current=true;
      try{const next = await saveSharedLibrary(change(old), old.revision, preserve);
        latest.current = next; setLibrary(next);
      }finally{saving.current=false;}
    });
    queue.current = task.catch(() => {});
    return task;
  }
  async function action(work: () => Promise<void>) {
    setBusy(true); setMessage(''); try { await work(); } catch (e) { setMessage(String(e)); } finally { setBusy(false); }
  }
  async function sourceAction(work: () => Promise<void>) {
    setBusy(true); try { await work(); } finally { setBusy(false); }
  }
  function leaveSources() { return !sourceDirty || window.confirm('Kaydedilmemiş kaynak değişikliklerini bırakmak istiyor musun?'); }
  if (!library) return <div className="studio loading"><h1>İçerik kütüphanesi</h1><p role="status">{message || 'Ortak kayıtlar açılıyor…'}</p>{message&&<div className="toolbar"><button onClick={()=>{setMessage('');setRetry(n=>n+1);}}>Yeniden bağlan</button><button onClick={()=>void readOriginalBrowserLibrary().then(downloadLibrary).catch(e=>setMessage(String(e)))}>Bu tarayıcıdaki yedeği indir</button></div>}</div>;
  const selected = library.selectedId;
  if (!home && selected && library.workspaces[selected]) {
    const initial = { ...library.workspaces[selected], ...workspacePath(library, selected) };
    return <EditorialStudio key={selected} managed={{
      initial, library, nodeId: selected, onExit: () => { setHome(true); setView('review'); },
      save: w => commit(old => ({ ...old, workspaces: { ...old.workspaces, [selected]: { ...w, ...workspacePath(old, selected) } } })),
      restore: w => commit(old => ({ ...old, recoveries: { ...old.recoveries, [selected]: old.workspaces[selected] }, workspaces: { ...old.workspaces, [selected]: { ...w, ...workspacePath(old, selected) } } })),
      recovery: async () => latest.current?.recoveries[selected] ?? null,
      openPrepared: async () => { await commit(installConstitutionPackage); setHome(false); },
      openStyleRevision: async () => { await commit(installStyleRevision); setHome(false); },
      openRights: async () => { await commit(installRightsPackage); setHome(false); },
      openAdministration: async key => { await commit(old => installAdministrationPackage(old, key)); setHome(false); },
      link: ids => commit(old => ({ ...old, links: { ...old.links, [selected]: ids } })),
      capture: source => {
        if (!source.title.trim() || !source.text.trim()) return Promise.reject(new Error('Kaynak adı ve metni gerekli.'));
        const sectionId = crypto.randomUUID();
        return commit(old => ({ ...old, sources: [...old.sources, { ...source, id: crypto.randomUUID(), sections: [{ id: sectionId, name: 'Çalışma bölümü', location: source.location, text: source.text }] }] }));
      },
    }}/>;
  }
  const courses = library.nodes.filter(n => n.kind === 'course');
  const matches = (node: CurriculumNode) => descendants(library, node.id).some(id => library.nodes.find(n => n.id === id)!.title.toLocaleLowerCase('tr').includes(search.toLocaleLowerCase('tr')));
  async function remove(node: CurriculumNode) {
    const ids = descendants(library!, node.id);
    const count = ids.reduce((n, id) => n + (library!.workspaces[id]?.drafts.length ?? 0), 0);
    if (!window.confirm(`“${node.title}” ile ${ids.length - 1} alt kayıt ve ${count} soru kalıcı silinecek. Kurtarma kayıtları ve konu bağlantıları da silinir; ortak kaynaklar kalır. Önce kütüphane yedeği indirmen önerilir. Onaylıyor musun?`)) return;
    await action(async () => { await commit(old => deleteNode(old, node.id)); setMessage('Seçilen dal ve içerikleri kalıcı silindi. Yalnız önceden indirdiğin yedekten geri getirilebilir.'); });
  }
  function nodeTools(node: CurriculumNode) {
    return <div className="tree-tools"><button disabled={busy} aria-label={`${node.title} düzenle`} onClick={() => setEditor({ ...node })}>Düzenle</button><button disabled={busy} aria-label={`${node.title} sil`} onClick={() => void remove(node)}>Sil</button></div>;
  }
  return <div className={`studio library-shell${view === 'review' ? ' review-shell' : ''}`}><aside className="sidebar"><div className="brand"><BookOpen/> sınav atölyesi</div><small>KAYMAKAMLIK KÜTÜPHANESİ</small><nav>
    <button disabled={busy || reviewDirty} className={view === 'review' ? 'active' : ''} onClick={() => { if (leaveSources()) setView('review'); }}><CheckCheck size={18}/> Soru kontrolü</button>
    <button disabled={busy || reviewDirty} className={view === 'publication' ? 'active' : ''} onClick={() => { if(leaveSources())setView('publication'); }}><PackageCheck size={18}/> Mobil aktarım</button>
    <button disabled={busy || reviewDirty} className={view === 'backup' ? 'active' : ''} onClick={() => { if(leaveSources())setView('backup'); }}><LibraryBig size={18}/> Yedekler</button>
    <details className="advanced-menu"><summary>İçerik araçları</summary>
      <button disabled={busy || reviewDirty} className={view === 'topics' ? 'active' : ''} onClick={() => { if (leaveSources()) setView('topics'); }}><LibraryBig size={18}/> Konu ağacı</button>
      <button disabled={busy || reviewDirty} className={view === 'sources' ? 'active' : ''} onClick={() => setView('sources')}><FileText size={18}/> Ortak kaynaklar</button>
      {selected && <button disabled={busy || reviewDirty} onClick={() => { if (leaveSources()) setHome(false); }}>İçerik editörü</button>}
    </details>
  </nav><div className="local-note"><p>{sharedEnabled?'İki panel aynı bilgisayar kaydını kullanır.':'Kontrol kararların bu tarayıcıda saklanır.'}</p><button onClick={() => downloadLibrary(library)}>Yedek indir</button></div></aside>
  <main className={view === 'review' ? 'review-main' : ''}><header><div><small>İÇERİK OPERASYONU</small><h1>{view === 'review' ? 'Soru kontrolü' : view === 'topics' ? 'Konu kütüphanesi' : view==='publication'?'Mobil aktarım':view==='backup'?'Yedekler':'Kaynak kütüphanesi'}</h1></div><span className="save-state">{busy ? 'Kaydediliyor…' : 'Kayıtlar açık'}</span></header>
    {message && <div className="notice" role="status">{message}</div>}
    <div className="sync-status" role="status">{syncMessage||(sharedEnabled?`Ortak kayıt · ${library.revision} · Tarayıcılar eşitlenir`:'Yerel tarayıcı kaydı')}</div>
    {view === 'review' && <ReviewDesk key={reviewVersion} library={library} commit={commit} busy={busy} onDirty={setReviewDirty} onBackup={() => downloadLibrary(library)} onLibrary={()=>setView('backup')}/>}
    {view==='publication'&&<PublicationDesk library={library} busy={busy} onExport={async keys=>{
      setBusy(true);try{
        const revision=library.revision;
        const built=await buildMobilePackage(library,keys);
        await commit(old=>{if(old.revision!==revision)throw new Error('Paket hazırlanırken kütüphane değişti. Yeniden dene; eski seçim yayımlanmadı.');return {...old,mobilePublication:built.publication};});
        return built.package;
      }finally{setBusy(false);}
    }}/>}
    {view !== 'review' && view!=='publication' && <>
    {view === 'topics' && <details className="card"><summary>Hazır paketler ve üretim rehberleri</summary><AdministrationContentCards disabled={busy} onOpen={key => void action(async () => { await commit(old => installAdministrationPackage(old, key)); setHome(false); })}/>
    {view === 'topics' && <RightsContentCard disabled={busy} onOpen={() => void action(async () => { await commit(installRightsPackage); setHome(false); })}/>}
    {view === 'topics' && <SourceRoadmap/>}
    {view === 'topics' && <PreparedContentCard disabled={busy} onOpen={() => void action(async () => { await commit(installConstitutionPackage); setHome(false); })}/>}
    <StyleRevisionCard disabled={busy} onOpen={() => void action(async () => { await commit(installStyleRevision); setHome(false); })}/></details>}
    {view === 'backup' && <>
    <section className="card"><h2>Kontrol ettiğin soruları koru</h2><p>Yedek; soruların tamamını, onaylarını, düzenlemelerini, notlarını ve arşiv kararlarını içerir. Mobil aktarım dosyası yalnız seçtiğin onaylı soruları içerir; kütüphane yedeğinin yerine geçmez.</p><p>Kullandığın adres: <strong>{window.location.origin}</strong>. {sharedEnabled?'Bu bilgisayardaki tarayıcılar ortak kayıt kullanır. Her değişiklikten önce dosya yedeği alınır. Başka bilgisayara taşırken yedek indir.':'Başka tarayıcıya geçerken bu yedeği yükle.'}</p></section>
    <button disabled={busy} onClick={() => void action(async () => { const previous = await sharedRecovery(); if (previous) { downloadLibrary(previous); setMessage('Geri yükleme öncesindeki kütüphane indirildi. İstersen yedek yükleme alanından geri getirebilirsin.'); } else { setMessage('Henüz kütüphane geri yükleme işlemi yapılmadı; kurtarma kopyası yok.'); } })}>Geri yükleme öncesi kopyayı indir</button>
    <section className="stats">{[['Ders', courses.length], ['Alt konu', Object.keys(library.workspaces).length], ['Soru', Object.values(library.workspaces).reduce((n, w) => n + w.drafts.length, 0)]].map(([label, count]) => <div className="count-box" key={label}><span>{label}</span><strong>{count}</strong></div>)}</section>
    <section className="card toolbar"><button onClick={() => downloadLibrary(library)}>Kütüphane yedeği indir</button><label className="file-button">Kütüphane yedeği yükle<input disabled={busy} type="file" accept=".json,application/json" onChange={async e => {
      const file = e.target.files?.[0]; e.target.value = ''; if (!file) return;
      await action(async () => {
        if (file.size > 30 * 1024 * 1024) throw new Error('Yedek en fazla 30 MB olabilir.');
        const imported = validateLibrary(JSON.parse(await file.text()));
        if (!leaveSources()) return;
        if (!window.confirm(`${imported.nodes.length} konu kaydı, ${imported.sources.length} kaynak içeren kütüphane mevcut kütüphanenin yerini alacak. Mevcut kütüphane indirilecek. Devam edilsin mi?`)) return;
        downloadLibrary(latest.current!); await commit(() => imported, true);
        try { localStorage.removeItem('exam-review-filters-v2'); localStorage.removeItem('exam-review-cursor-v2'); sessionStorage.removeItem('exam-review-filters-v1'); sessionStorage.removeItem('exam-review-cursor-v1'); } catch { /* Optional review position only. */ }
        setReviewVersion(n=>n+1); setView('review'); setSourceDirty(false);
        setMessage('Kütüphane geri yüklendi. Onaylar ve notlar korundu; kontrol bekleyen sorulardan devam edebilirsin.');
      });
    }}/></label></section></>}
    {view === 'topics' ? <><section className="card"><div className="toolbar"><h2>Ders → konu → alt konu</h2><button className="primary" disabled={busy} onClick={() => setEditor({ kind: 'course', parentId: null, title: '' })}><Plus size={16}/> Ders ekle</button></div><label>Konu ağacında ara<input value={search} onChange={e => setSearch(e.target.value)} placeholder="Ders, konu veya alt konu adı"/></label>
      {!courses.length && <p>İlk dersini ekleyerek başlayabilirsin.</p>}
      {courses.filter(matches).map(course => <section className="course-tree" key={course.id}><div className="tree-row"><h3>{course.title}</h3>{nodeTools(course)}<button disabled={busy} onClick={() => setEditor({ kind: 'topic', parentId: course.id, title: '' })}>Konu ekle</button></div>
        {library.nodes.filter(n => n.parentId === course.id).map(topic => <div className="topic-branch" key={topic.id}><div className="tree-row"><strong>{topic.title}</strong>{nodeTools(topic)}<button disabled={busy} onClick={() => setEditor({ kind: 'subtopic', parentId: topic.id, title: '' })}>Alt konu ekle</button></div>
          {library.nodes.filter(n => n.parentId === topic.id).map(sub => <div className="subtopic-row" key={sub.id}><button className="text-button" disabled={busy} onClick={() => void action(async () => { await commit(old => ({ ...old, selectedId: sub.id })); setHome(false); })}><BookOpen size={16}/>{sub.title}</button><span className="badge">{library.workspaces[sub.id]?.drafts.length ?? 0} soru</span><span className="badge">{library.links[sub.id]?.length ?? 0} bölüm</span>{nodeTools(sub)}</div>)}
        </div>)}
      </section>)}
    </section>
    {editor && <div className="modal-backdrop"><section className="card modal-card" role="dialog" aria-modal="true" aria-label="Konu kaydı"><h2>{editor.id ? 'Kaydı düzenle' : 'Yeni kayıt'}</h2><form onSubmit={e => { e.preventDefault(); void action(async () => { await commit(old => editor.id ? updateNode(old, editor.id, editor.title, editor.parentId) : addNode(old, editor.kind, editor.parentId, editor.title)); setEditor(null); }); }}>
      <label>Ad<input autoFocus required maxLength={150} value={editor.title} onChange={e => setEditor({ ...editor, title: e.target.value })}/></label>
      {editor.kind !== 'course' && <label>Üst kayıt<select value={editor.parentId ?? ''} onChange={e => setEditor({ ...editor, parentId: e.target.value })}>{library.nodes.filter(n => n.kind === (editor.kind === 'topic' ? 'course' : 'topic')).map(n => <option key={n.id} value={n.id}>{n.kind === 'topic' ? `${library.nodes.find(p => p.id === n.parentId)?.title} / ` : ''}{n.title}</option>)}</select></label>}
      <p className="muted">Konu dalını taşımak içindeki soruları ve kaynak kayıtlarını korur. Tek tek soru taşıma yoktur.</p>
      {message && <p role="alert">{message}</p>}<div className="toolbar"><button className="primary" disabled={busy}>Kaydet</button><button type="button" disabled={busy} onClick={() => setEditor(null)}>Vazgeç</button></div>
    </form></section></div>}</> : view==='sources' ? <SourceManager library={library} busy={busy} onDirty={setSourceDirty} onSave={(source: LibrarySource) => sourceAction(async () => {
      await commit(old => {
        const removed = new Set(old.sources.find(s => s.id === source.id)?.sections.filter(s => !source.sections.some(next => next.id === s.id)).map(s => s.id) ?? []);
        return { ...old, sources: old.sources.some(s => s.id === source.id) ? old.sources.map(s => s.id === source.id ? source : s) : [...old.sources, source], links: Object.fromEntries(Object.entries(old.links).map(([id, ids]) => [id, ids.filter(s => !removed.has(s))])) };
      });
      setMessage('Ortak kaynak kaydedildi. Mevcut soru kaynakları ve üretim metinleri değiştirilmedi.');
    })} onDelete={source => sourceAction(async () => {
      await commit(old => {
        const sections = new Set(old.sources.find(s => s.id === source.id)?.sections.map(s => s.id) ?? []);
        return { ...old, sources: old.sources.filter(s => s.id !== source.id), links: Object.fromEntries(Object.entries(old.links).map(([id, ids]) => [id, ids.filter(s => !sections.has(s))])) };
      });
      setMessage('Ortak kaynak ve bölüm bağlantıları kalıcı silindi. Sorulardaki kaynak kopyaları korundu.');
    })}/> : null}
    </>}
  </main></div>;
}

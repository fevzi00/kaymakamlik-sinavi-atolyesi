import { useEffect, useRef, useState } from 'react';
import { ArrowUpRight, BookOpen, Check, Download, FileText, LayoutDashboard, Sparkles } from 'lucide-react';
import { duplicateGroups, emptyWorkspace, importDrafts, kinds, makePrompt, packagePreview, readWorkspace, reviewWarnings, saveWorkspace, warnings } from './editorial';
import type { Draft, Kind, Workspace } from './editorial';
import './studio.css';
import BackupControls from './BackupControls';
import PilotCard from './pilot/PilotCard';
import ReviewInbox from './pilot/ReviewInbox';
import SourcePicker from './library/SourcePicker';
import type { Library } from './library/library';
import type { Source } from './editorial';
import DraftTable from './library/DraftTable';
import DuplicateComparison from './library/DuplicateComparison';
import ProductionPlanner from './ProductionPlanner';
import { productionModes } from './productionTypes';
import type { ProductionMode } from './productionTypes';
import PreparedContentCard, { StyleRevisionCard, RightsContentCard, AdministrationContentCards } from './content/PreparedContentCard';
import type { AdministrationPackageKey } from './content/installPackage';
import { examStyleWarnings } from './examWriting';
import SourceRoadmap from './content/SourceRoadmap';

const tabs = ['Genel bakış', 'Kaynak & üretim', 'İçerik masası', 'Paket önizlemesi'];
const statuses = { draft: 'Taslak', review: 'İncelemede', approved: 'Onaylı' };
function download(value: unknown, name: string) {
  const url = URL.createObjectURL(new Blob([JSON.stringify(value, null, 2)], { type: 'application/json' }));
  const a = document.createElement('a'); a.href = url; a.download = name; a.click(); setTimeout(() => URL.revokeObjectURL(url), 1000);
}
export default function EditorialStudio({ managed }: { managed?: {
  initial: Workspace; library: Library; nodeId: string; onExit: () => void;
  save: (w: Workspace) => Promise<void>; restore: (w: Workspace) => Promise<void>;
  recovery: () => Promise<Workspace | null>; link: (ids: string[]) => Promise<void>;
  capture: (source: Source) => Promise<void>;
  openPrepared?: () => Promise<void>;
  openStyleRevision?: () => Promise<void>;
  openRights?: () => Promise<void>;
  openAdministration?: (key: AdministrationPackageKey) => Promise<void>;
} }) {
  const [w, setW] = useState<Workspace>(() => managed?.initial ?? emptyWorkspace());
  const [ready, setReady] = useState(false); const [storageFailed, setStorageFailed] = useState(false);
  const [saveState, setSaveState] = useState('Açılıyor…'); const [tab, setTab] = useState(0);
  const [message, setMessage] = useState(''); const [raw, setRaw] = useState(''); const [prompt, setPrompt] = useState('');
  const [selected, setSelected] = useState<string[]>([]); const [active, setActive] = useState<string | null>(null);
  const [counts, setCounts] = useState<Record<Kind, number>>({ single_choice: 10, true_false: 5, fill_blank: 5, flashcard: 5 });
  const [range, setRange] = useState({ start: 1, end: 1 }); const [ocr, setOcr] = useState(false); const [busy, setBusy] = useState(false);
  const cancellation = useRef<AbortController | null>(null);
  const [pendingSave, setPendingSave] = useState(false);
  const [saveFailed, setSaveFailed] = useState(false);
  const [retrySave, setRetrySave] = useState(0);
  const [reportDirty, setReportDirty] = useState(false);
  const [productionDirty, setProductionDirty] = useState(false);
  useEffect(() => { let live = true; (managed ? Promise.resolve(managed.initial) : readWorkspace()).then(value => { if (live) { if (value) setW(value); setReady(true); } }).catch(() => { if (live) { setStorageFailed(true); setMessage('Yerel kayıt açılamadı. Verilerin üzerine yazılmaması için çalışma durduruldu.'); } }); return () => { live = false; cancellation.current?.abort(); }; }, []);
  useEffect(() => {
    if (!ready) return;
    let live = true;
    setPendingSave(true); setSaveFailed(false); setSaveState('Kaydediliyor…');
    // Start writes immediately; IndexedDB serializes transactions on this store.
    (managed ? managed.save(w) : saveWorkspace(w)).then(() => { if (live) { setPendingSave(false); setSaveState('Bu tarayıcıya kaydedildi'); } }).catch(error => { if (live) { setSaveFailed(true); setPendingSave(false); setSaveState('Kayıt başarısız — yedek indir'); setMessage(`Yerel kayıt başarısız. Yedeğini indir. ${String(error)}`); } });
    return () => { live = false; };
  }, [w, ready, retrySave]);
  useEffect(() => {
    if (!pendingSave && !saveFailed && !raw.trim() && !busy) return;
    const warn = (event: BeforeUnloadEvent) => { event.preventDefault(); event.returnValue = ''; };
    window.addEventListener('beforeunload', warn);
    return () => window.removeEventListener('beforeunload', warn);
  }, [pendingSave, saveFailed, raw, busy]);
  const draft = w.drafts.find(d => d.id === active);
  const duplicates = duplicateGroups(w.drafts.filter(d => !d.archived));
  const updateDraft = (patch: Partial<Draft>) => setW(old => ({ ...old, drafts: old.drafts.map(d => d.id === active ? { ...d, ...patch, status: 'draft' } : d) }));
  function approve() {
    const warnCount = reviewWarnings(w.drafts).filter(warning => selected.includes(warning.id)).length;
    if (warnCount && !window.confirm(`${warnCount} uyarı var. Eksik alanlara rağmen seçilen içerikleri onaylamak istiyor musun?`)) return;
    setW(old => ({ ...old, drafts: old.drafts.map(d => selected.includes(d.id) ? { ...d, status: 'approved' } : d) }));
    setMessage(`${selected.length} içerik onaylandı. Henüz mobil uygulamada yayınlanmadı.`);
  }
  async function pdf(file?: File) {
    if (!file) return;
    if (w.source.text.trim() && !window.confirm('PDF’den alınan metin mevcut kaynak metninin yerini alacak. Devam edilsin mi?')) return;
    setBusy(true); const controller = new AbortController(); cancellation.current = controller;
    try {
      const { extractPdf } = await import('./pdfText');
      const text = await extractPdf(file, range.start, range.end, ocr, controller.signal, setMessage);
      if (!controller.signal.aborted) { setW(old => ({ ...old, source: { ...old.source, title: old.source.title || file.name, location: `Sayfa ${range.start}–${range.end}`, text } })); setPrompt(''); setMessage('Metin alındı. Özellikle OCR sonucu ve sayfa sırasını üretimden önce kontrol et.'); }
    } catch (e) { setMessage(controller.signal.aborted ? 'PDF işlemi iptal edildi.' : String(e)); }
    finally { cancellation.current = null; setBusy(false); }
  }
  if (!ready) return <main className="studio loading"><h1>İçerik Atölyesi</h1><p>{storageFailed ? message : 'Çalışma alanı açılıyor…'}</p></main>;
  const approved = w.drafts.filter(d => d.status === 'approved' && !d.archived);
  return <div className="studio"><aside className="sidebar"><div className="brand"><BookOpen size={26}/> sınav<span>atölyesi</span></div><small>İÇERİK YÖNETİMİ</small><nav aria-label="Ana menü">{tabs.map((name, i) => <button key={name} className={tab === i ? 'active' : ''} onClick={() => setTab(i)}>{[<LayoutDashboard key="0" size={18}/>, <Sparkles key="1" size={18}/>, <FileText key="2" size={18}/>, <Check key="3" size={18}/>][i]}{name}</button>)}</nav><div className="local-note"><strong>Yerel çalışma alanı</strong><p>İçerikler bu tarayıcıda saklanır. Ücretli AI API’si kullanılmaz.</p><button onClick={() => download(w, 'atolye-yedek.json')}>Yedek indir <Download size={14}/></button></div></aside>
    <main><header><div><small>KAYMAKAMLIK / EDİTORYAL ÇALIŞMA</small><h1>{tabs[tab]}</h1></div><span className="save-state">{saveState}</span></header>
      {message && <div className="notice" role="status">{message}<button aria-label="Bildirimi kapat" onClick={() => setMessage('')}>×</button></div>}
      {saveFailed && <button onClick={() => setRetrySave(n => n + 1)}>Kaydı yeniden dene</button>}
      {managed && <div className="card toolbar"><button disabled={pendingSave || saveFailed || busy} onClick={() => { if ((raw.trim() || reportDirty || productionDirty) && !window.confirm('Aktarılmamış AI yanıtı veya rapor metni kaybolacak. Kütüphaneye dönülsün mü?')) return; managed.onExit(); }}>← Konu kütüphanesi</button><span>{w.course} / {w.topic} / {w.subtopic}</span></div>}
      {managed && tab === 1 && <SourcePicker library={managed.library} nodeId={managed.nodeId} onApply={async (source, ids) => { await managed.link(ids); setW(old => ({ ...old, source })); setPrompt(''); }} onCapture={() => managed.capture(w.source)}/>}
      {tab === 0 && <PilotCard/>}
      {tab === 0 && <AdministrationContentCards disabled={pendingSave || saveFailed || busy || productionDirty || reportDirty || !!raw.trim()} onOpen={managed?.openAdministration ? key => { void managed.openAdministration!(key).catch(e => setMessage(String(e))); } : undefined}/>}
      {tab === 0 && <RightsContentCard disabled={pendingSave || saveFailed || busy || productionDirty || reportDirty || !!raw.trim()} onOpen={managed?.openRights ? () => { void managed.openRights!().catch(e => setMessage(String(e))); } : undefined}/>}
      {tab === 0 && <SourceRoadmap/>}
      {tab === 0 && <StyleRevisionCard disabled={pendingSave || saveFailed || busy || productionDirty || reportDirty || !!raw.trim()} onOpen={managed?.openStyleRevision ? () => { void managed.openStyleRevision!().catch(e => setMessage(String(e))); } : undefined}/>}
      {tab === 2 && draft && examStyleWarnings(draft).length > 0 && <section className="notice"><div><strong>Yazım kontrolü</strong>{examStyleWarnings(draft).map(message => <p key={message}>{message}</p>)}<small>Bu basit kontrol, çeldirici kalitesini veya ÖSYM’ye eşdeğerliği doğrulamaz.</small></div></section>}
      {tab === 0 && <PreparedContentCard disabled={pendingSave || saveFailed || busy || productionDirty || reportDirty || !!raw.trim()} onOpen={managed?.openPrepared ? () => { void managed.openPrepared!().catch(e => setMessage(String(e))); } : undefined}/>}
      <div hidden={tab !== 1}><ProductionPlanner workspace={w} onChange={setW} onMessage={setMessage} onDirty={setProductionDirty}/></div>
      {tab === 2 && draft && <section className="card"><h2>Üretim dayanağı</h2><label>Hedef öğrenme modu<select value={draft.productionMode ?? ''} onChange={e => updateDraft({ productionMode: e.target.value ? e.target.value as ProductionMode : undefined })}><option value="">İçerik türünden belirle</option>{Object.entries(productionModes).filter(([, mode]) => mode.kind === draft.kind).map(([key, mode]) => <option key={key} value={key}>{mode.label}</option>)}</select></label><label>Öğrenme kazanımı<textarea maxLength={2000} value={draft.learningObjective ?? ''} onChange={e => updateDraft({ learningObjective: e.target.value })}/></label><label>Soruya özel kaynak dayanağı<input maxLength={2000} value={draft.sourceReference ?? ''} onChange={e => updateDraft({ sourceReference: e.target.value })}/></label><p className="muted">Bu alanlarda değişiklik içeriği yeniden taslak durumuna alır. Mod etiketi mobilde ayrı öğrenme havuzunu belirler. Onaylı içerikleri ana menüde Mobil aktarım bölümünden telefona taşıyabilirsin.</p></section>}
      <div hidden={tab !== 0}><ReviewInbox drafts={w.drafts} onDirty={setReportDirty} onOpen={id => { setActive(id); setTab(2); }}/></div>
      {tab === 2 && <DuplicateComparison drafts={w.drafts} onOpen={setActive} onArchive={id => { setW(old => ({ ...old, drafts: old.drafts.map(d => d.id === id ? { ...d, archived: true } : d) })); setSelected(ids => ids.filter(value => value !== id)); }}/>}
      {tab === 3 && duplicates.length > 0 && <section className="card" aria-label="Tekrar eden soru uyarıları"><h2>{duplicates.length} soru metninde tekrar bulundu</h2><p>Aynı türde, harf büyüklüğü ve boşluk farkları dışında aynı metinler. Anlamsal benzerlik kontrolü değildir. Hiçbir içerik silinmedi; farklı yanıt ve seçenekleri inceleyerek karar ver.</p>{duplicates.map(group => <div key={group.ids[0]} className="notice"><div><strong>{group.prompt}</strong><p>{kinds[group.kind]} · {group.ids.length} kayıt</p><div className="toolbar">{group.ids.map(id => <button key={id} onClick={() => { setActive(id); setTab(2); }}>Soru #{w.drafts.findIndex(d => d.id === id) + 1} incele</button>)}</div></div></div>)}</section>}
      {tab === 0 && <BackupControls workspace={w} disabled={pendingSave || saveFailed || busy || !!raw.trim()} onMessage={setMessage} restoreManaged={managed?.restore} readManagedRecovery={managed?.recovery} onRestore={restored => { setW(managed ? { ...restored, course: managed.initial.course, topic: managed.initial.topic, subtopic: managed.initial.subtopic } : restored); setSelected([]); setActive(null); setPrompt(''); setRaw(''); }}/>}
      {tab === 0 && <><section className="hero"><small>BİLGİDEN ÖĞRENMEYE</small><h2>İyi içerik,<br/>iyi bir başlangıçtır.</h2><p>Kaynağını seç. Taslağını üret. Kontrol ederek ilerle.</p><button className="primary" onClick={() => setTab(1)}>İlk üretimi hazırla <ArrowUpRight size={18}/></button><span className="hero-symbol" aria-hidden="true">Aa</span></section><section className="stats">{(['draft', 'review', 'approved'] as const).map(s => <button key={s} onClick={() => setTab(2)}><span>{statuses[s]}</span><strong>{w.drafts.filter(d => !d.archived && d.status === s).length.toString().padStart(2, '0')}</strong><small>{s === 'approved' ? 'Paket seçimine hazır' : 'İçerik masasında çalış'}</small></button>)}</section><section className="card"><small>BU ALT KONU</small><h2>{w.course}</h2><p>{w.topic} / {w.subtopic}</p><p>{w.drafts.filter(d => !d.archived).length} aktif soru · Önce senin kontrolün</p><button onClick={() => setTab(1)}>Kaynağı ve üretim planını aç →</button></section></>}
      {tab === 1 && <><section className="card"><h2>01 — Çalışmanın çerçevesi</h2><div className="fields">{(['course', 'topic', 'subtopic'] as const).map((key, i) => <label key={key}>{['Ders', 'Konu', 'Alt konu'][i]}<input readOnly={!!managed} value={w[key]} onChange={e => { setW({ ...w, [key]: e.target.value }); setPrompt(''); }}/></label>)}</div><label>Paket erişimi<select value={w.access} onChange={e => setW({ ...w, access: e.target.value as Workspace['access'] })}><option value="free">Ücretsiz</option><option value="premium">Premium</option></select></label><p className="muted">Bu çalışma alanı seçili alt konuya aittir. Adlarını kütüphaneden düzenleyebilirsin. Erişim etiketi ödeme duvarını henüz etkinleştirmez.</p></section>
        <section className="card"><h2>02 — Kaynak bölümü</h2><p>Onayladığın kaynaktan ilgili bölümü yapıştır veya PDF’den al. PDF içeriği AI servisine gönderilmez. OCR, ilk kullanımda ücretsiz dil dosyalarını indirir.</p><div className="fields">{(['title', 'location', 'checkedAt'] as const).map((key, i) => <label key={key}>{['Kaynak adı', 'Madde / sayfa / bağlantı', 'Mevzuat kontrol tarihi'][i]}<input type={key === 'checkedAt' ? 'date' : 'text'} value={w.source[key]} onChange={e => { setW({ ...w, source: { ...w.source, [key]: e.target.value } }); setPrompt(''); }}/></label>)}</div><div className="toolbar"><label>İlk sayfa<input type="number" min="1" value={range.start} onChange={e => setRange({ ...range, start: +e.target.value })}/></label><label>Son sayfa<input type="number" min="1" value={range.end} onChange={e => setRange({ ...range, end: +e.target.value })}/></label><label className="check"><input type="checkbox" checked={ocr} onChange={e => setOcr(e.target.checked)}/>Her sayfada OCR</label><label className="file-button">PDF’den metin al<input aria-label="PDF yükle" type="file" accept="application/pdf,.pdf" disabled={busy} onChange={e => { void pdf(e.target.files?.[0]); e.target.value = ''; }}/></label>{busy && <button onClick={() => cancellation.current?.abort()}>İptal</button>}</div><label>Üretilecek kaynak metni<textarea rows={10} value={w.source.text} onChange={e => { setW({ ...w, source: { ...w.source, text: e.target.value } }); setPrompt(''); }}/></label></section>
        <section className="card"><h2>03 — Ücretsiz AI için üretim talimatı</h2><div className="fields">{(Object.keys(kinds) as Kind[]).map(k => <label key={k}>{kinds[k]}<input type="number" min="0" max="30" value={counts[k]} onChange={e => { setCounts({ ...counts, [k]: +e.target.value }); setPrompt(''); }}/></label>)}</div><button className="primary" onClick={() => { try { setPrompt(makePrompt(w, counts)); } catch (e) { setMessage(String(e)); } }}>Talimatı hazırla</button>{prompt && <><label>AI aracına aktarılacak talimat<textarea rows={8} readOnly value={prompt}/></label><button onClick={async () => { try { await navigator.clipboard.writeText(prompt); setMessage('Talimat kopyalandı. Seçtiğin ücretsiz AI aracına yapıştırabilirsin.'); } catch { setMessage('Kopyalama izni yok. Metni seçerek elle kopyala.'); } }}>Talimatı kopyala</button></>}<p className="muted">Dış AI aracına göndereceğin metni sen seçersin. API anahtarı veya ücretli bağlantı yok.</p></section>
        <section className="card"><h2>04 — AI yanıtını taslak olarak içe aktar</h2><label>JSON yanıtı<textarea rows={8} value={raw} onChange={e => setRaw(e.target.value)} placeholder={'{"summary":"…","concepts":[],"questions":[…]}'}/></label><button className="primary" disabled={!raw.trim()} onClick={() => { try { const imported = importDrafts(raw, w.source); setW({ ...w, summary: imported.summary, concepts: imported.concepts, drafts: [...w.drafts, ...imported.drafts] }); setRaw(''); setTab(2); setMessage(`${imported.drafts.length} yeni taslak eklendi. Hiçbiri otomatik onaylanmadı.`); } catch (e) { setMessage(`İçe aktarılamadı: ${String(e)}`); } }}>Taslakları ekle</button></section></>}
      {tab === 2 && <><section className="card"><h2>Öğrenme notları</h2><label>Kısa özet<textarea value={w.summary} onChange={e => setW({ ...w, summary: e.target.value })}/></label><label>Kavramlar (her satır bir kavram)<textarea value={w.concepts.join('\n')} onChange={e => setW({ ...w, concepts: e.target.value.split('\n') })}/></label></section><DraftTable drafts={w.drafts} selected={selected} onSelect={setSelected} onOpen={setActive} onApprove={approve} onReview={() => setW({ ...w, drafts: w.drafts.map(d => selected.includes(d.id) ? { ...d, status: 'review' } : d) })} onArchive={archived => { setW({ ...w, drafts: w.drafts.map(d => selected.includes(d.id) ? { ...d, archived } : d) }); setSelected([]); }} onDelete={() => { setW({ ...w, drafts: w.drafts.filter(d => !selected.includes(d.id)) }); if (active && selected.includes(active)) setActive(null); setSelected([]); setMessage('Seçilen sorular kalıcı silindi. Yalnız önceki yedeğinden geri getirilebilir.'); }}/>{draft && <section className="edit-grid"><div className="card"><h2>İçeriği düzenle</h2><label>Soru / ön yüz<textarea value={draft.prompt} onChange={e => updateDraft({ prompt: e.target.value })}/></label>{(draft.kind === 'single_choice' || draft.kind === 'fill_blank') && <label>Seçenekler (her satır bir seçenek)<textarea value={draft.options.join('\n')} onChange={e => updateDraft({ options: e.target.value.split('\n') })}/></label>}<label>Zorluk seviyesi<select value={draft.difficulty ?? ''} onChange={e => updateDraft({ difficulty: e.target.value ? Number(e.target.value) as 1 | 2 | 3 : undefined })}><option value="">Henüz sınıflandırılmadı</option><option value="1">Temel</option><option value="2">Gelişen</option><option value="3">İleri</option></select></label><label>Doğru yanıt / arka yüz<input value={draft.answer} onChange={e => updateDraft({ answer: e.target.value })}/></label><label>Açıklama<textarea value={draft.explanation} onChange={e => updateDraft({ explanation: e.target.value })}/></label>{(['title', 'location', 'checkedAt'] as const).map((k, i) => <label key={k}>{['Kaynak adı', 'Kaynak konumu', 'Kontrol tarihi'][i]}<input type={k === 'checkedAt' ? 'date' : 'text'} value={draft.source[k]} onChange={e => updateDraft({ source: { ...draft.source, [k]: e.target.value } })}/></label>)}<p className="muted">{warnings(draft).join(' · ') || 'Eksik alan uyarısı yok. Bu, doğruluk denetimi yerine geçmez.'}</p></div><Preview key={JSON.stringify(draft)} draft={draft}/></section>}</>}
      {tab === 3 && <section className="card"><small>MANUEL SEÇİM / YAYIN ÖNCESİ</small><h2>Paketini gözden geçir</h2><p>{w.course} → {w.topic} → {w.subtopic}</p><p>Erişim: {w.access === 'free' ? 'Ücretsiz' : 'Premium'} · {selected.filter(id => approved.some(d => d.id === id)).length} onaylı içerik seçili</p><div className="fields">{Object.entries(kinds).map(([k, label]) => <div className="count-box" key={k}><span>{label}</span><strong>{approved.filter(d => d.kind === k && selected.includes(d.id)).length}</strong></div>)}</div>{approved.map(d => <label className="check release-row" key={d.id}><input type="checkbox" checked={selected.includes(d.id)} onChange={e => setSelected(e.target.checked ? [...selected, d.id] : selected.filter(id => id !== d.id))}/><span>{d.prompt || 'Metinsiz içerik'} <small>({warnings(d).length} uyarı)</small></span></label>)}{!approved.length && <p className="empty">Önce içerik masasında taslakları onayla.</p>}<button className="primary" onClick={() => { try { const pack = packagePreview(w, selected.filter(id => approved.some(d => d.id === id))); download(pack, 'kaymakamlik-inceleme-paketi.json'); setMessage('İnceleme paketi indirildi. Mobil yayın yapılmadı.'); } catch (e) { setMessage(String(e)); } }}>İnceleme paketini indir <Download size={16}/></button><p className="notice">Bu adım yayın önizlemesidir. Güvenli bulut yayınlama ve mobil senkronizasyon bağlantısı henüz bu atölyeye bağlanmadı. Dosya doğrudan mobil yayın biçimi değildir.</p></section>}
    </main></div>;
}
function Preview({ draft: d }: { draft: Draft }) {
  const [answer, setAnswer] = useState(''); const [shown, setShown] = useState(false);
  const options = (d.kind === 'single_choice' || d.kind === 'fill_blank') ? d.options : d.kind === 'true_false' ? ['true', 'false'] : [];
  return <div className="phone"><small>ETKİLEŞİMLİ ÖNİZLEME</small><div className="phone-progress"/><span className="badge">{kinds[d.kind]}</span><h2>{d.prompt || 'Soru metni'}</h2>{options.map((o, i) => <button className={answer === o ? 'chosen' : ''} key={i} onClick={() => { setAnswer(o); setShown(false); }}>{d.kind === 'true_false' ? o === 'true' ? 'Doğru' : 'Yanlış' : o}</button>)}<button className="primary" onClick={() => setShown(true)}>{d.kind === 'flashcard' ? 'Kartı çevir' : 'Yanıtı kontrol et'}</button>{shown && <div className="feedback"><strong>{d.kind === 'flashcard' ? d.answer : answer.trim().toLocaleLowerCase('tr') === d.answer.trim().toLocaleLowerCase('tr') && d.answer ? 'Doğru yanıt' : `Beklenen yanıt: ${d.answer || 'Henüz girilmedi'}`}</strong><p>{d.explanation || 'Açıklama henüz eklenmedi.'}</p></div>}<small>Temsili mobil görünüm; gerçek Flutter ekranı değildir.</small></div>;
}

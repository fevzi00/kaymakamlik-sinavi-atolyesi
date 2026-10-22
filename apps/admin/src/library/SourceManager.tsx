import { useEffect, useRef, useState } from 'react';
import type { Library, LibrarySource } from './library';

export default function SourceManager({ library, busy, onSave, onDelete, onDirty }: {
  library: Library; busy: boolean; onSave: (s: LibrarySource) => Promise<void>; onDelete: (s: LibrarySource) => Promise<void>; onDirty: (dirty: boolean) => void;
}) {
  const [editing, setEditing] = useState<LibrarySource | null>(null);
  const [dirty, setDirty] = useState(false); const [working, setWorking] = useState(false);
  const [pdfWorking, setPdfWorking] = useState(false);
  const [message, setMessage] = useState(''); const [query, setQuery] = useState('');
  const [start, setStart] = useState(1); const [end, setEnd] = useState(1); const [ocr, setOcr] = useState(false);
  const controller = useRef<AbortController | null>(null);
  useEffect(() => { onDirty(dirty || working); }, [dirty, working, onDirty]);
  useEffect(() => () => { controller.current?.abort(); onDirty(false); }, [onDirty]);
  useEffect(() => {
    if (!dirty && !working) return;
    const warn = (e: BeforeUnloadEvent) => { e.preventDefault(); e.returnValue = ''; };
    window.addEventListener('beforeunload', warn); return () => window.removeEventListener('beforeunload', warn);
  }, [dirty, working]);
  const disabled = busy || working;
  function choose(source: LibrarySource) {
    if (dirty && !window.confirm('Kaydedilmemiş kaynak değişiklikleri bırakılacak. Devam edilsin mi?')) return;
    setEditing(structuredClone(source)); setDirty(false); setMessage('');
  }
  function patch(change: Partial<LibrarySource>) { setEditing(old => old ? { ...old, ...change } : null); setDirty(true); }
  async function pdf(file?: File) {
    if (!file || !editing) return;
    if (editing.text && !window.confirm('PDF metni kaynak metninin yerini alacak; kayıtlı bölümler değişmeyecek. Devam edilsin mi?')) return;
    setWorking(true); setPdfWorking(true); const abort = new AbortController(); controller.current = abort;
    try {
      const { extractPdf } = await import('../pdfText');
      const text = await extractPdf(file, start, end, ocr, abort.signal, setMessage);
      if (!abort.signal.aborted) { patch({ text }); setMessage('Metin alındı. Özellikle OCR sonucunu gözden geçirip kaydet.'); }
    } catch (e) { setMessage(abort.signal.aborted ? 'PDF işlemi iptal edildi.' : String(e)); }
    finally { controller.current = null; setWorking(false); setPdfWorking(false); }
  }
  return <div className="source-layout"><aside className="card source-list"><label>Kaynak ara<input value={query} onChange={e => setQuery(e.target.value)}/></label>
    <button className="primary" disabled={disabled} onClick={() => choose({ id: crypto.randomUUID(), title: '', location: '', checkedAt: '', text: '', sections: [] })}>+ Yeni kaynak</button>
    {library.sources.filter(s => s.title.toLocaleLowerCase('tr').includes(query.toLocaleLowerCase('tr'))).map(s => <button key={s.id} disabled={disabled} onClick={() => choose(s)}>{s.title}<br/><small>{s.sections.length} bölüm</small></button>)}
  </aside><section className="card">{!editing ? <><h2>Kaynağı bir kez hazırla</h2><p>Resmî metinlerini burada sakla, isimlendirilmiş bölümlere ayır ve birçok alt konuda kullan. Kaynağın herkese açık olması kullanım izni anlamına gelmez; kaynak seçimi ve inceleme senin kontrolündedir.</p></> : <>
    <div className="toolbar"><h2>Kaynak düzenleyici</h2><span className="library-dirty">{dirty ? 'Kaydedilmemiş değişiklikler' : 'Kaynak çalışma kopyası'}</span></div>
    <fieldset disabled={disabled}><label>Kaynak adı<input required maxLength={200} value={editing.title} onChange={e => patch({ title: e.target.value })}/></label>
    <div className="fields"><label>Bağlantı / yayın bilgisi<input value={editing.location} onChange={e => patch({ location: e.target.value })}/></label><label>Son kontrol tarihi<input type="date" value={editing.checkedAt} onChange={e => patch({ checkedAt: e.target.value })}/></label></div>
    <div className="fields"><label>İlk PDF sayfası<input type="number" min={1} value={start} onChange={e => setStart(+e.target.value)}/></label><label>Son PDF sayfası<input type="number" min={1} value={end} onChange={e => setEnd(+e.target.value)}/></label></div>
    <label className="check"><input type="checkbox" checked={ocr} onChange={e => setOcr(e.target.checked)}/>Her sayfada OCR kullan</label>
    <label className="file-button">PDF’den metin al<input type="file" accept=".pdf,application/pdf" onChange={e => { void pdf(e.target.files?.[0]); e.target.value = ''; }}/></label>
    <label>Kaynak metni<textarea rows={10} value={editing.text} onChange={e => patch({ text: e.target.value })}/></label>
    <p className="muted">PDF cihazda işlenir. OCR ilk kullanımda ücretsiz dil dosyalarını indirir. Kaynak metni değiştiğinde aşağıdaki bölümler ve eski sorular otomatik değişmez.</p>
    <div className="toolbar"><h3>İsimlendirilmiş bölümler</h3><button type="button" onClick={() => patch({ sections: [...editing.sections, { id: crypto.randomUUID(), name: '', location: '', text: '' }] })}>Boş bölüm ekle</button><button type="button" disabled={!editing.text.trim()} onClick={() => patch({ sections: [...editing.sections, { id: crypto.randomUUID(), name: 'Tam metin', location: editing.location, text: editing.text }] })}>Metinden bölüm oluştur</button></div>
    {editing.sections.map((s, i) => <div className="source-section" key={s.id}><label>Bölüm adı<input value={s.name} onChange={e => patch({ sections: editing.sections.map((v, n) => n === i ? { ...v, name: e.target.value } : v) })}/></label><label>Madde / sayfa aralığı<input value={s.location} onChange={e => patch({ sections: editing.sections.map((v, n) => n === i ? { ...v, location: e.target.value } : v) })}/></label><label>Bu bölümün üretim metni<textarea rows={5} value={s.text} onChange={e => patch({ sections: editing.sections.map((v, n) => n === i ? { ...v, text: e.target.value } : v) })}/></label>
      <p className="muted">{Object.values(library.links).filter(ids => ids.includes(s.id)).length} alt konuya bağlı</p>
      <button type="button" onClick={() => { if (window.confirm('Bölüm kaydettiğinde kalıcı silinecek ve konu bağlantıları kaldırılacak. Soruların kaynak kopyaları korunur. Devam edilsin mi?')) patch({ sections: editing.sections.filter(v => v.id !== s.id) }); }}>Bölümü kaldır</button>
    </div>)}
    </fieldset>
    {pdfWorking && <button onClick={() => controller.current?.abort()}>PDF işlemini iptal et</button>}
    {message && <p role="status" className="notice">{message}</p>}
    <div className="toolbar"><button className="primary" disabled={disabled || !editing.title.trim() || editing.sections.some(s => !s.name.trim())} onClick={async () => {
      setWorking(true); try { await onSave(editing); setDirty(false); setMessage('Kaynak kaydedildi.'); } catch (e) { setMessage(`Kaydedilemedi: ${String(e)}`); } finally { setWorking(false); }
    }}>Kaynağı kaydet</button>
    {library.sources.some(s => s.id === editing.id) && <button disabled={disabled} onClick={async () => {
      if (!window.confirm('Kaynak ve bütün bölümleri kalıcı silinecek. Konu bağlantıları kaldırılacak; eski sorular ve üretim metinleri korunacak. Onaylıyor musun?')) return;
      setWorking(true); try { await onDelete(editing); setEditing(null); setDirty(false); setMessage(''); } catch (e) { setMessage(String(e)); } finally { setWorking(false); }
    }}>Kaynağı kalıcı sil</button>}</div>
  </>}</section></div>;
}

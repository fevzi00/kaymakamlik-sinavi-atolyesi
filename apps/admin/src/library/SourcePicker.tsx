import { useState } from 'react';
import { composeSource } from './library';
import type { Library } from './library';
import type { Source } from '../editorial';

export default function SourcePicker({ library, nodeId, onApply, onCapture }: {
  library: Library; nodeId: string; onApply: (source: Source, ids: string[]) => Promise<void>; onCapture: () => Promise<void>;
}) {
  const [ids, setIds] = useState(library.links[nodeId] ?? []);
  const [message, setMessage] = useState(''); const [busy, setBusy] = useState(false);
  return <section className="card"><h2>Ortak kaynak bölümleri</h2>
    <p className="muted">Birden fazla bölüm seçebilirsin. Uygulama, üretim metninin anlık kopyasını oluşturur; mevcut soruların kaynak kayıtları değişmez. Eksik kontrol tarihi tamamlanmış sayılmaz.</p>
    {!library.sources.length && <p>Henüz ortak kaynak yok. Buradaki kaynak metnini kütüphaneye ekleyebilir veya kütüphane ekranından kaynak oluşturabilirsin.</p>}
    {library.sources.map(source => <fieldset key={source.id}><legend>{source.title}</legend>{source.sections.map(section => <label className="check" key={section.id}><input type="checkbox" checked={ids.includes(section.id)} onChange={e => setIds(e.target.checked ? [...ids, section.id] : ids.filter(id => id !== section.id))}/>{section.name} · {section.location || 'Konum belirtilmemiş'}</label>)}</fieldset>)}
    <div className="toolbar"><button disabled={busy || !ids.length} onClick={async () => {
      if (!window.confirm('Seçilen bölümler üretim kaynak metninin yerini alacak. Mevcut sorular değişmeyecek. Devam edilsin mi?')) return;
      setBusy(true); try { await onApply(composeSource(library, ids), ids); setMessage('Bölümler bağlandı ve üretim metnine alındı.'); } catch (e) { setMessage(String(e)); } finally { setBusy(false); }
    }}>Bölümleri üretime al</button><button disabled={busy} onClick={async () => { setBusy(true); try { await onCapture(); setMessage('Kaynak metni yeni bir ortak kaynak ve bölüm olarak kaydedildi.'); } catch (e) { setMessage(String(e)); } finally { setBusy(false); } }}>Bu çalışma kaynağını kütüphaneye ekle</button></div>
    {message && <p role="status">{message}</p>}
  </section>;
}

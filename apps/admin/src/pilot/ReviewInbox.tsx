import { useEffect, useState } from 'react';
import data from '../../../../packages/pilot_content/assets/constitution.json';
import { matchesPilot, parseReviewReport, reviewIssues } from './reviewReport';
import type { ReviewReport } from './reviewReport';
import type { Draft } from '../editorial';

const storageKey = 'editorial.mobile-review.v1';
export default function ReviewInbox({ drafts, onOpen, onDirty }: { drafts: Draft[]; onOpen: (id: string) => void; onDirty?: (dirty: boolean) => void }) {
  const [raw, setRaw] = useState('');
  const [report, setReport] = useState<ReviewReport | null>(null);
  const [message, setMessage] = useState('');
  const [filter, setFilter] = useState('Tümü');
  const [search, setSearch] = useState('');
  useEffect(() => { onDirty?.(!!raw.trim()); }, [raw, onDirty]);
  useEffect(() => {
    try { const saved = localStorage.getItem(storageKey); if (saved) setReport(parseReviewReport(saved)); }
    catch { setMessage('Önceki rapor açılamadı. Kayıt korunuyor; yeni aktarım için önce ham kaydı indir.'); }
  }, []);
  useEffect(() => {
    if (!raw.trim()) return;
    const warn = (e: BeforeUnloadEvent) => { e.preventDefault(); e.returnValue = ''; };
    window.addEventListener('beforeunload', warn);
    return () => window.removeEventListener('beforeunload', warn);
  }, [raw]);
  function download(text: string) {
    const url = URL.createObjectURL(new Blob([text], { type: 'application/json' }));
    const a = document.createElement('a'); a.href = url; a.download = 'mobil-inceleme-raporu.json'; a.click();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
  }
  function importReport() {
    try {
      const parsed = parseReviewReport(raw);
      const previous = localStorage.getItem(storageKey);
      if (previous && !window.confirm('Bu rapor önceki raporun yerini alacak. Önceki rapor ayrıca indirilecek. Devam edilsin mi?')) return;
      if (previous) download(previous);
      localStorage.setItem(storageKey, JSON.stringify(parsed));
      setReport(parsed); setRaw(''); setFilter('Tümü'); setSearch('');
      setMessage(`${parsed.reviews.length} inceleme kaydedildi. Soru içerikleri ve onay durumları değiştirilmedi.`);
    } catch (error) { setMessage(`Rapor aktarılamadı; mevcut kayıt değiştirilmedi. ${String(error)}`); }
  }
  const rows = report?.reviews.filter(r => (filter === 'Tümü' || (filter === 'Eşleşmeyen' ? !matchesPilot(r, data.questions) : r.issues.includes(filter))) && `${r.prompt} ${r.note}`.toLocaleLowerCase('tr').includes(search.toLocaleLowerCase('tr'))) ?? [];
  return <section className="card" aria-label="Mobil inceleme raporları">
    <small>MOBİLDEN EDİTÖRE</small><h2>Pilot inceleme kutusu</h2>
    <p>Telefonda “Raporu dışa aktar” üzerinden kopyaladığın JSON’u buraya yapıştır veya dosyasını seç. Bu işlem soru üretmez, düzenlemez veya onaylamaz.</p>
    <label>Mobil rapor JSON’u<textarea rows={5} value={raw} onChange={e => setRaw(e.target.value)}/></label>
    <div className="toolbar"><button className="primary" disabled={!raw.trim()} onClick={importReport}>Raporu doğrula ve kaydet</button>
      <label className="file-button">JSON dosyası seç<input type="file" accept=".json,application/json" onChange={async e => {
        const file = e.target.files?.[0]; e.target.value = ''; if (!file) return;
        try { if (file.size > 512 * 1024) throw new Error('Dosya en fazla 512 KB olabilir.');
          if (raw.trim() && !window.confirm('Yapıştırılmış metin seçilen dosyayla değiştirilecek. Devam edilsin mi?')) return;
          setRaw(await file.text());
        } catch (error) { setMessage(String(error)); }
      }}/></label>
      <button onClick={() => { try { const saved = localStorage.getItem(storageKey); if (saved) download(saved); else setMessage('İndirilecek kayıt yok.'); } catch (error) { setMessage(String(error)); } }}>Kayıtlı ham raporu indir</button>
    </div>
    {message && <p className="notice" role="status">{message}</p>}
    {report && <><p>{new Date(report.created_at).toLocaleString('tr-TR')} · {report.reviews.length} inceleme · {report.reviews.filter(r => !matchesPilot(r, data.questions)).length} eşleşmeyen soru</p>
      <p className="muted">Yalnız son rapor bu tarayıcıda saklanır; atölye yedeğinden ayrıdır. Kaynak doğrulaması ve yayın onayı değildir. İşaret bulunmaması, sorunun onaylandığı anlamına gelmez.</p>
      <div className="fields"><label>İncelemelerde ara<input value={search} onChange={e => setSearch(e.target.value)} placeholder="Soru veya not"/></label>
        <label>Filtre<select value={filter} onChange={e => setFilter(e.target.value)}>{['Tümü', ...reviewIssues, 'Eşleşmeyen'].map(x => <option key={x}>{x}</option>)}</select></label></div>
      {rows.length === 0 && <p>Bu görünümde inceleme yok.</p>}
      {rows.map(row => {
        const current = matchesPilot(row, data.questions);
        const candidates = current ? drafts.filter(d => d.kind === row.kind && d.prompt === row.prompt && d.answer === row.expected_answer) : [];
        return <article className="card" key={row.question_id}>
          <small>{row.question_id} · Madde {row.article}</small><h3>{row.prompt}</h3>
          <p>{row.issues.length ? row.issues.join(' · ') : 'Not bırakılmış'}</p>
          <p style={{ whiteSpace: 'pre-wrap', overflowWrap: 'anywhere' }}>{row.note || 'Ek not yok.'}</p>
          <p><strong>Mobildeki yanıt:</strong> {row.expected_answer}</p>
          {!current && <p className="notice">Rapordaki soru, mevcut pilotla eşleşmiyor. Eski veya değiştirilmiş rapor olabilir; otomatik eşleştirme yapılmadı.</p>}
          {current && candidates.length === 0 && <p className="muted">Çalışma alanında metni ve yanıtı aynı bir taslak yok. Pilot yedeğini yüklemiş olman gerekir; düzenlenmiş taslaklar da burada otomatik eşleştirilmez.</p>}
          {candidates.map((d, i) => <button key={d.id} onClick={() => onOpen(d.id)}>Eşleşen taslağı aç{candidates.length > 1 ? ` (${i + 1})` : ''}</button>)}
          {candidates.length > 1 && <p className="muted">Birden fazla eşleşme var. Kaynak ve seçenekleri karşılaştırarak doğru taslağı seç.</p>}
        </article>;
      })}</>}
  </section>;
}

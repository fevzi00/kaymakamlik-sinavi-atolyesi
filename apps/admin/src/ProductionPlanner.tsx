import { useEffect, useState } from 'react';
import type { Workspace } from './editorial';
import { batchPrompt, importBatch, levelNames, nextBatch, productionCoverage } from './production';
import type { ProductionBatch } from './production';
import { productionModes } from './productionTypes';

export default function ProductionPlanner({ workspace: w, onChange, onMessage, onDirty }: {
  workspace: Workspace; onChange: (w: Workspace) => void; onMessage: (message: string) => void; onDirty: (dirty: boolean) => void;
}) {
  const [prepared, setPrepared] = useState<{ batch: ProductionBatch; prompt: string; snapshot: string } | null>(null);
  const [raw, setRaw] = useState('');
  useEffect(() => { onDirty(!!raw.trim()); }, [raw, onDirty]);
  useEffect(() => {
    if (!raw.trim()) return;
    const warn = (event: BeforeUnloadEvent) => { event.preventDefault(); event.returnValue = ''; };
    window.addEventListener('beforeunload', warn);
    return () => window.removeEventListener('beforeunload', warn);
  }, [raw]);
  const rows = productionCoverage(w);
  const stale = prepared !== null && prepared.snapshot !== JSON.stringify(w);
  const active = w.drafts.filter(d => !d.archived);
  const total = (key: 'target' | 'existing' | 'ready') => rows.reduce((sum, row) => sum + (row[key] ?? 0), 0);
  return <section className="card" aria-label="Büyük havuz üretim planı">
    <small>KAYNAK VE KAZANIM ODAKLI</small><h2>Üretim planı · {rows.some(r => r.target !== null) ? `${total('target')} planlanan etkinlik` : 'Hedef henüz belirlenmedi'}</h2>
    <p>Bu plan seçili çalışma alanına aittir: {w.topic} / {w.subtopic}. Dar alt konuları sayıyı doldurmak için şişirme; hedefi kapsayacak kaynak ve kazanım kapsamı oluştur.</p>
    <div className="fields"><div className="count-box">Tekil, seviyeli kayıt<strong>{total('existing')}</strong></div><div className="count-box">Onaylı ve teknik kontrolleri geçen<strong>{total('ready')}</strong></div><div className="count-box">Seviyesi eksik aktif kayıt<strong>{active.filter(d => !d.difficulty).length}</strong></div></div>
    <p className="muted">Sabit 950 hedefi ve otomatik seviye oranları kaldırıldı. Boş hedef planlanmadı, sıfır hedef bu seviyede üretim istenmiyor demektir. Hedefi kapsam ve kazanımlara göre belirle; tekrarlar sayıyı şişirmesin. Teknik kontrol yayın veya doğruluk onayı değildir.</p>
    <label>Hedef gerekçesi / kapsam sınırı<textarea maxLength={4000} value={w.productionPlanReason ?? ''} onChange={e => onChange({ ...w, productionPlanReason: e.target.value })} placeholder="Hangi kazanımları, neden bu mod ve seviyelerde çalıştıracağız? Kaynak hangi kapsamla sınırlı?"/></label>
    <label>Kaynakla desteklenen öğrenme kazanımları (her satıra bir kazanım)
      <textarea rows={5} maxLength={20000} value={w.productionObjectives ?? ''} onChange={e => onChange({ ...w, productionObjectives: e.target.value })} placeholder="Örneğin: Cumhuriyetin niteliklerini ilgili maddeye dayanarak ayırt eder."/>
    </label>
    <div className="table-scroll"><table><caption>Altı mod × üç seviye üretim ve kontrol takibi</caption><thead><tr><th>Mod / seviye</th><th>Hedef</th><th>Mevcut</th><th>Onaylı</th><th>Kontrolleri geçen</th><th>Üretilecek</th><th>İşlem</th></tr></thead><tbody>
      {rows.map(row => <tr key={`${row.mode}-${row.level}`}><td>{productionModes[row.mode].label}<br/><small>{levelNames[row.level]}</small></td><td><input aria-label={`${productionModes[row.mode].label} ${levelNames[row.level]} hedefi`} style={{ minWidth: 90 }} type="number" min={0} max={1000} step={1} placeholder="Plansız" value={row.target ?? ''} onChange={e => {
        const value = e.target.value === '' ? null : Number(e.target.value);
        if (value !== null && (!Number.isInteger(value) || value < 0 || value > 1000)) return;
        const targets: [number | null, number | null, number | null] = [...(w.productionTargets?.[row.mode] ?? [null, null, null])];
        targets[row.level - 1] = value;
        onChange({ ...w, productionTargets: { ...w.productionTargets, [row.mode]: targets } });
      }}/></td><td>{row.existing}</td><td>{row.approved}</td><td>{row.ready}</td><td>{row.toProduce ?? '—'}</td><td><button disabled={!row.toProduce || !w.productionPlanReason?.trim()} onClick={() => {
        if (raw.trim() && !window.confirm('Aktarılmamış yanıt temizlenecek. Yeni parti hazırlansın mı?')) return;
        try {
          const batch = nextBatch(w, row.mode, row.level);
          if (!batch) return;
          const prompt = batchPrompt(w, batch, w.productionObjectives ?? '');
          setPrepared({ batch, prompt, snapshot: JSON.stringify(w) }); setRaw('');
          onMessage(`${productionModes[row.mode].label} / ${levelNames[row.level]}: ${batch.count} içeriklik talimat hazır. Ücretsiz AI aracına elle aktarabilirsin.`);
        } catch (error) { onMessage(String(error)); }
      }}>{row.toProduce ? `En fazla ${Math.min(25, row.toProduce)} üret` : row.target === null ? 'Hedef bekliyor' : 'Hedef dolu'}</button></td></tr>)}
    </tbody></table></div>
    {prepared && <div>
      <h3>{productionModes[prepared.batch.mode].label} · {levelNames[prepared.batch.level]} · en fazla {prepared.batch.count} içerik</h3>
      {stale && <p className="notice">Kaynak, kazanım veya içerik değişti. Yanıtı eklemeden önce tablodan güncel parti talimatını yeniden hazırla.</p>}
      <label>Ücretsiz AI için talimat<textarea rows={8} readOnly value={prepared.prompt}/></label>
      <button disabled={stale} onClick={async () => { try { await navigator.clipboard.writeText(prepared.prompt); onMessage('Talimat kopyalandı.'); } catch { onMessage('Metni seçerek elle kopyalayabilirsin.'); } }}>Talimatı kopyala</button>
      <label>Bu partiye ait JSON yanıtı<textarea rows={8} value={raw} onChange={e => setRaw(e.target.value)}/></label>
      <button className="primary" disabled={stale || !raw.trim()} onClick={() => {
        try {
          const imported = importBatch(raw, w, prepared.batch);
          onChange({ ...w, drafts: [...w.drafts, ...imported.drafts] });
          setRaw(''); setPrepared(null);
          onMessage(`${imported.drafts.length} taslak eklendi. Mevcut özet, kavramlar ve sorular korundu; otomatik onay veya yayın yapılmadı.`);
        } catch (error) { onMessage(String(error)); }
      }}>Kontrol et ve taslakları ekle</button>
    </div>}
    <p className="muted">Ücretsiz araçlarla manuel kopyala/yapıştır akışı. Kaynak ve kazanımlar bu tarayıcıda kaydedilir; hazırlanmış talimat ve aktarılmamış yanıtı sayfayı kapatmadan önce sakla. Parti kontrolleri kaynak doğruluğunu veya anlamsal tekrarları otomatik doğrulamaz.</p>
  </section>;
}

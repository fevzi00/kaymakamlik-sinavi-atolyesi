import { useState } from 'react';
import { kinds, warnings } from '../editorial';
import type { Draft } from '../editorial';
import { filterDrafts } from './draftFilters';

export default function DraftTable({ drafts, selected, onSelect, onOpen, onApprove, onReview, onArchive, onDelete }: {
  drafts: Draft[]; selected: string[]; onSelect: (ids: string[]) => void; onOpen: (id: string) => void;
  onApprove: () => void; onReview: () => void; onArchive: (archive: boolean) => void; onDelete: () => void;
}) {
  const [filters, setFilters] = useState({ search: '', kind: '', status: '', warningsOnly: false, archive: 'active' });
  const visible = filterDrafts(drafts, filters);
  const change = (patch: Partial<typeof filters>) => { setFilters({ ...filters, ...patch }); onSelect([]); };
  return <section className="card"><div className="toolbar"><h2>İçerik masası <span className="badge">{visible.length} / {drafts.length}</span></h2></div>
    <div className="fields"><label>Soru, yanıt veya kaynakta ara<input value={filters.search} onChange={e => change({ search: e.target.value })}/></label>
      <label>Tür<select value={filters.kind} onChange={e => change({ kind: e.target.value })}><option value="">Tüm türler</option>{Object.entries(kinds).map(([key, label]) => <option key={key} value={key}>{label}</option>)}</select></label>
      <label>Durum<select value={filters.status} onChange={e => change({ status: e.target.value })}><option value="">Tüm durumlar</option><option value="draft">Taslak</option><option value="review">İncelemede</option><option value="approved">Onaylı</option></select></label>
      <label>Arşiv<select value={filters.archive} onChange={e => change({ archive: e.target.value })}><option value="active">Aktif içerikler</option><option value="archived">Arşivdekiler</option><option value="all">Tümü</option></select></label></div>
    <label className="check"><input type="checkbox" checked={filters.warningsOnly} onChange={e => change({ warningsOnly: e.target.checked })}/>Yalnız eksik alan uyarısı olanlar</label>
    <div className="toolbar"><span>{selected.length} seçili</span><button disabled={!selected.length || selected.some(id => drafts.find(d => d.id === id)?.archived)} onClick={onApprove}>Onayla</button><button disabled={!selected.length} onClick={onReview}>İncelemeye al</button><button disabled={!selected.length} onClick={() => onArchive(true)}>Arşivle</button><button disabled={!selected.length} onClick={() => onArchive(false)}>Arşivden çıkar</button><button disabled={!selected.length} onClick={() => { if (window.confirm(`${selected.length} soru kalıcı silinecek. İşlem geri alınamaz; gerekiyorsa önce alt konu yedeğini indir. Onaylıyor musun?`)) onDelete(); }}>Kalıcı sil</button></div>
    <p className="muted">Filtre değiştiğinde seçim temizlenir. Sorular başka konuya taşınmaz. Arşivlenen içerik yayın paketine alınmaz; düzenlenen soru yeniden taslak olur.</p>
    <div className="table-scroll"><table><thead><tr><th><input type="checkbox" aria-label="Görünen soruları seç" checked={!!visible.length && visible.every(d => selected.includes(d.id))} onChange={e => onSelect(e.target.checked ? visible.map(d => d.id) : [])}/></th><th>İçerik</th><th>Tür</th><th>Durum</th><th>Kontrol</th></tr></thead><tbody>{visible.map(d => <tr key={d.id}><td><input type="checkbox" aria-label={`${d.prompt} seç`} checked={selected.includes(d.id)} onChange={e => onSelect(e.target.checked ? [...selected, d.id] : selected.filter(id => id !== d.id))}/></td><td><button className="text-button" onClick={() => onOpen(d.id)}>{d.prompt || 'Metinsiz taslak'}</button>{d.archived && <span className="badge">Arşiv</span>}</td><td>{kinds[d.kind]}</td><td>{({ draft: 'Taslak', review: 'İncelemede', approved: 'Onaylı' })[d.status]}</td><td>{warnings(d).length ? `${warnings(d).length} uyarı` : 'Alanlar tamam'}</td></tr>)}</tbody></table></div>
    {!visible.length && <p className="empty">Bu filtrelere uygun içerik yok.</p>}
  </section>;
}

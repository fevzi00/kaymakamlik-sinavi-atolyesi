import { useState } from 'react';
import { duplicateGroups, kinds } from '../editorial';
import type { Draft } from '../editorial';

export default function DuplicateComparison({ drafts, onArchive, onOpen }: {
  drafts: Draft[]; onArchive: (id: string) => void; onOpen: (id: string) => void;
}) {
  const groups = duplicateGroups(drafts.filter(d => !d.archived));
  const [pair, setPair] = useState<string[]>([]);
  const compared = pair.map(id => drafts.find(d => d.id === id)).filter((d): d is Draft => !!d);
  if (!groups.length && !compared.length) return null;
  return <section className="card"><h2>Tekrarları karşılaştır</h2><p className="muted">Aynı tür ve normalleştirilmiş soru metni karşılaştırılır; anlamsal benzerlik veya doğruluk garantisi değildir. Arşivleme geri alınabilir, kalıcı silme ayrı işlemdir.</p>
    {groups.map(group => <div className="notice" key={group.ids[0]}><div><strong>{group.prompt}</strong><p>{kinds[group.kind]} · {group.ids.length} aktif kopya</p><div className="toolbar">{group.ids.slice(1).map((id, i) => <button key={id} onClick={() => setPair([group.ids[0], id])}>1. ve {i + 2}. kaydı karşılaştır</button>)}</div></div></div>)}
    {compared.length === 2 && <><div className="comparison-grid">{compared.map(d => <article key={d.id} className="card"><small>{d.archived ? 'ARŞİVDE' : 'AKTİF'} · {d.id.slice(0, 8)}</small><h3>{d.prompt}</h3><p><strong>Yanıt:</strong> {d.answer || 'Eksik'}</p>{d.options.length > 0 && <ol>{d.options.map((o, i) => <li key={i}>{o}</li>)}</ol>}<p><strong>Açıklama:</strong> {d.explanation || 'Eksik'}</p><p><strong>Kaynak:</strong> {d.source.title || 'Eksik'} · {d.source.location || 'Konum eksik'}</p><p>Kontrol: {d.source.checkedAt || 'Eksik'} · Durum: {d.status}</p><div className="toolbar"><button onClick={() => onOpen(d.id)}>Düzenleyicide aç</button><button disabled={!!d.archived} onClick={() => onArchive(d.id)}>Bu kopyayı arşivle</button></div></article>)}</div><button onClick={() => setPair([])}>İkisini de koru / karşılaştırmayı kapat</button></>}
  </section>;
}

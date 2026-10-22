import { useState } from 'react';
import { readinessLabels, sourceCandidates, sourceMapReference, topicSourcePlans } from './sourceMap';
import type { Readiness } from './sourceMap';

export default function SourceRoadmap() {
 const [filter, setFilter] = useState<Readiness | ''>('');
 const [query, setQuery] = useState('');
 const rows = topicSourcePlans.filter(row => (!filter || row.readiness === filter) && `${row.course} ${row.topic}`.toLocaleLowerCase('tr').includes(query.toLocaleLowerCase('tr')));
 return <section className="card" aria-label="Kaynak ve kazanım haritası"><h2>Kaynak ve kazanım haritası</h2>
   <p>Soru üretimi kapalı. Mevcut içeriklerin kontrolü, düzeltmesi ve onaylıların yayını devam ediyor. Aşağıdaki 8 ders / 24 başlık haritası 9 Ekim 2026 tarihli araştırma kaydıdır; yeni üretim planı veya yayın onayı değildir. Durumlar kendiliğinden güncellenmez.</p>
   <p className="muted">{sourceMapReference.note} Referans: <a href={sourceMapReference.url} target="_blank" rel="noreferrer">{sourceMapReference.exam}</a>.</p>
   <div className="fields"><label>Durum<select value={filter} onChange={e => setFilter(e.target.value as Readiness | '')}><option value="">Tümü</option>{Object.entries(readinessLabels).map(([key, label]) => <option key={key} value={key}>{label} ({topicSourcePlans.filter(r => r.readiness === key).length})</option>)}</select></label><label>Ders veya konu ara<input value={query} onChange={e => setQuery(e.target.value)}/></label></div>
   {rows.map(row => <details key={row.id}><summary style={{ cursor: 'pointer', padding: '12px 0' }}><strong>{row.course} / {row.topic}</strong> · {readinessLabels[row.readiness]}</summary><p>{row.scope}</p><p><strong>Kazanımlar:</strong> {row.objectives.join(' · ')}</p><p><strong>Tarihsel kaynak notu:</strong> {row.next}</p>{row.sources.map(id => { const source = sourceCandidates.find(s => s.id === id)!; return <p key={id}><a href={source.url} target="_blank" rel="noreferrer">{source.title}</a><br/><small>{source.evidence}</small></p>; })}{!row.sources.length && <p className="muted">Bu tarihsel haritada incelenmiş kaynak bağlantısı yok; ilgili mevcut içeriğin yayın dayanağı ayrıca doğrulanmalı.</p>}</details>)}
   {!rows.length && <p>Eşleşen başlık yok.</p>}
   <p className="muted">Kamuya açık olmak yeniden kullanım izni değildir. Yayınlar kopyalanmaz; özgün taslaklar kaynakla kontrol edilir. Mevzuat, veri yılı, sürüm ve kullanım koşulları yayın öncesi yeniden gözden geçirilir.</p>
 </section>;
}

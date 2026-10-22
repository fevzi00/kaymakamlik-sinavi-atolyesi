import {useState} from 'react';
import type {Library} from './library';
import {mobileCandidates,mobileBlockers,downloadMobilePackage} from '../mobilePublication';
import type {MobilePackage} from '../mobilePublication';
import {reviewItems} from '../review';
import {productionModes} from '../productionTypes';
import {modeOf} from '../production';
import './publication.css';

export default function PublicationDesk({library,busy,onExport}:{library:Library;busy:boolean;onExport:(keys:string[])=>Promise<MobilePackage>}) {
 const candidates=mobileCandidates(library),peers=reviewItems(library);
 const [selected,setSelected]=useState<string[]>(()=>library.mobilePublication?.selectedKeys.filter(k=>candidates.some(i=>i.key===k))??[]);
 const [course,setCourse]=useState('');const [query,setQuery]=useState('');const [message,setMessage]=useState('');
 const checks=new Map(candidates.map(i=>[i.key,mobileBlockers(i,peers)]));
 const visible=candidates.filter(i=>(!course||i.course===course)&&`${i.topic} ${i.subtopic} ${i.draft.prompt}`.toLocaleLowerCase('tr').includes(query.toLocaleLowerCase('tr')));
 const chosen=candidates.filter(i=>selected.includes(i.key));
 const stale=selected.length!==chosen.length;
 const bad=chosen.some(i=>checks.get(i.key)!.length>0);
 const removed=library.mobilePublication?.selectedKeys.filter(k=>!selected.includes(k))??[];
 const premium=chosen.filter(i=>i.workspace.access==='premium').length;
 async function exportFile(){
  if(removed.length&&!window.confirm(`Bu tam paket, önceki seçimden ${removed.length} soruyu dışarıda bırakıyor. Telefonda bu sorular bu paketin aktif havuzundan çıkarılacak; çalışma geçmişi korunacak. Devam edilsin mi?`))return;
  setMessage('');try{const pack=await onExport(selected);downloadMobilePackage(pack);setMessage(`v${pack.version} paketi hazır: ${pack.items.length} içerik. JSON dosyasını uygulamada İçerik paketleri → Dosya seç ile yükle. Buluta veya Store’a yayın yapılmadı.`);}catch(e){setMessage(e instanceof Error?e.message:String(e));}
 }
 return <section className="publication-desk" aria-label="Mobil yayın paketi">
  <section className="card"><small>ONAYLI İÇERİK → TELEFON · YEREL AKTARIM</small><h2>Mobil paketi hazırla</h2>
   <p>Yalnız aktif ve onaylı içerikler listelenir. Kaynak, cevap, seçenek, mod veya seviye eksiği olan soru pakete alınamaz. Bu dosya kütüphane yedeği değildir.</p>
   <p className="notice">Her sürüm bu paketin <strong>tam seçimidir</strong>. Güncellemede kalmasını istediğin eski soruları da seç. Diğer paketler, demo içerikleri ve çalışma geçmişi silinmez.</p>
   <div className="publication-stats"><span>{candidates.length} onaylı içerik</span><span>{selected.length} seçili</span><span>{removed.length} önceki seçimden çıkarılan</span><span>Sıradaki sürüm: {(library.mobilePublication?.version??0)+1}</span></div>
   <div className="publication-filters"><label>Ders<select disabled={busy} value={course} onChange={e=>setCourse(e.target.value)}><option value="">Bütün dersler</option>{[...new Set(candidates.map(i=>i.course))].sort().map(c=><option key={c}>{c}</option>)}</select></label><label>Soru / konu ara<input disabled={busy} value={query} onChange={e=>setQuery(e.target.value)} placeholder="Konu veya soru metni"/></label></div>
   <div className="toolbar"><button disabled={busy} onClick={()=>setSelected([...new Set([...selected,...visible.filter(i=>checks.get(i.key)!.length===0).map(i=>i.key)])])}>Görünen uygun onaylıları seç</button><button disabled={busy} onClick={()=>setSelected(selected.filter(k=>!visible.some(i=>i.key===k)))}>Görünen seçimi kaldır</button></div>
   <div className="publication-modes">{Object.entries(productionModes).map(([key,mode])=><span key={key}>{mode.label}: {chosen.filter(i=>modeOf(i.draft)===key).length}</span>)}</div>
   <p>{chosen.length-premium} ücretsiz · {premium} premium. Premium içerikler aktarılır fakat abonelik altyapısı bağlanana kadar mobil çalışma havuzunda kilitli kalır.</p>
   {stale&&<p role="alert">Seçilen içeriklerden biri artık onaylı/aktif değil. Seçimi temizleyip yeniden yap.</p>}
   {message&&<p role="status">{message}</p>}
   <div className="toolbar"><button className="primary" disabled={busy||!selected.length||bad||stale} onClick={()=>void exportFile()}>{busy?'Paket hazırlanıyor…':'Mobil JSON paketini indir'}</button><button disabled={busy} onClick={()=>setSelected([])}>Bütün seçimi temizle</button></div>
   <p className="muted">Sürüm kaydı yerel kütüphanede tutulur. Kaynak metinleri, özel editör notları, kontrol kutuları ve kullanıcı verileri dosyaya alınmaz. Dosya bütünlük kontrolü imza veya sunucu yetkilendirmesi değildir; yalnız kendi panelinden aldığın dosyayı yükle.</p>
  </section>
  {!visible.length&&<section className="card"><p>Bu filtrede onaylı içerik yok. Önce Soru kontrolü ekranında uygun soruları onayla.</p></section>}
  <div className="publication-list">{visible.map(i=><label key={i.key} className="publication-row"><input type="checkbox" disabled={busy||checks.get(i.key)!.length>0} checked={selected.includes(i.key)} onChange={e=>setSelected(e.target.checked?[...selected,i.key]:selected.filter(k=>k!==i.key))}/><span><small>{i.course} → {i.topic} → {i.subtopic} · {productionModes[modeOf(i.draft)].label} · Seviye {i.draft.difficulty??'eksik'} · {i.workspace.access==='free'?'Ücretsiz':'Premium'}</small><strong>{i.draft.prompt}</strong>{checks.get(i.key)!.map(error=><em key={error}>{error}</em>)}</span></label>)}</div>
 </section>;
}

import { useEffect, useMemo, useState } from 'react';
import type { Draft } from '../editorial';
import type { Library } from './library';
import { preparedCatalog, preparedTotal, installMissingPrepared } from '../content/preparedCatalog';
import { contentSnapshot, currentReview, reviewBlockers, reviewItems, saveReview, deleteReview, restoreReview, suggestedRevision, relevantEvidence } from '../review';
import {suppliedSourceLink} from '../content/source-expansion/sourceLinks';
import type { ReviewItem } from '../review';
import { modeOf, levelNames } from '../production';
import { productionModes } from '../productionTypes';
import { examStyleWarnings } from '../examWriting';
import './review.css';
import './review-simple.css';
import EditorSuggestion from './EditorSuggestion';
import { allReviewFilters, filterReviewItems, emptyReviewReason } from './reviewList';
import type { ReviewFilters } from './reviewList';
import { defaultReviewFilters, readReviewFilters, readReviewCursor, reviewCursorKey, reviewFilterKey } from './reviewPosition';

const labels={draft:'Kontrol bekliyor',review:'Düzenleme bekliyor',approved:'Yayına hazır'};
type Filters=ReviewFilters;
function initialFilters():Filters {
 try {return readReviewFilters(localStorage,sessionStorage);}catch{return {...defaultReviewFilters};}
}
function sourceLink(location:string) {
 const url=location.split(/\s[·|]\s|\n/)[0];
 try {const parsed=new URL(url);return ['https:','http:'].includes(parsed.protocol)?parsed.href:null;}catch{return null;}
}
export default function ReviewDesk({library,commit,busy,onDirty,onBackup,onLibrary}:{library:Library;commit:(change:(old:Library)=>Library)=>Promise<void>;busy:boolean;onDirty:(dirty:boolean)=>void;onBackup:()=>void;onLibrary:()=>void}) {
 const items=useMemo(()=>reviewItems(library),[library]);
 const [filters,setFilters]=useState(initialFilters);
 const [filterOpen,setFilterOpen]=useState(false);
 const {course,workspace,mode,status,search}=filters;
 const [active,setActive]=useState(()=>{try{return readReviewCursor(localStorage,sessionStorage);}catch{return '';}});
 const [editorVersion,setEditorVersion]=useState(0);
 const [dirty,setDirty]=useState(false);const [working,setWorking]=useState(false);const [message,setMessage]=useState('');
 const [undo,setUndo]=useState<{workspaceId:string;draft:Draft}|null>(null);
 const locked=busy||working;
 const filtered=filterReviewItems(items,filters);
 const emptyReason=emptyReviewReason(library,items);
 const storageOrigin=typeof window==='undefined'?'bu adres':window.location.origin;
 const current=filtered.find(i=>i.key===active)??filtered[0];
 const currentKey=current?.key;
 const index=current?filtered.findIndex(i=>i.key===current.key):-1;
 const missing=preparedCatalog.filter(p=>!library.workspaces[`${p.id}-workspace`]);
 const archived=Object.values(library.workspaces).flatMap(w=>w.drafts).filter(d=>d.archived).length;
 useEffect(()=>{onDirty(dirty||working);return()=>onDirty(false);},[dirty,working,onDirty]);
 useEffect(()=>{if(currentKey)try{localStorage.setItem(reviewCursorKey,currentKey);}catch{/* Content remains in IndexedDB. */}},[currentKey]);
 useEffect(()=>{try{localStorage.setItem(reviewFilterKey,JSON.stringify(filters));}catch{/* Optional convenience only. */}},[filters]);
 useEffect(()=>{if(!dirty&&!working)return;const warn=(e:BeforeUnloadEvent)=>{e.preventDefault();e.returnValue='';};window.addEventListener('beforeunload',warn);return()=>window.removeEventListener('beforeunload',warn);},[dirty,working]);
 function navigate(change:()=>void) {
  if(locked)return;
  if(dirty&&!window.confirm('Kaydedilmemiş not veya düzenleme var. Kaydetmeden geçilsin mi?'))return;
  setDirty(false);setEditorVersion(v=>v+1);change();
 }
 function filter(patch:Partial<Filters>){navigate(()=>{setFilters(f=>({...f,...patch}));setActive('');});}
 async function loadPrepared() {
  setWorking(true);setMessage('');try{await commit(installMissingPrepared);setFilters({...allReviewFilters});setActive('');setMessage('Eksik paketler eklendi; mevcut düzenlemeler, onaylar ve silmeler korundu. Bütün aktif sorular gösteriliyor.');}catch(e){setMessage(String(e));}finally{setWorking(false);}
 }
 async function decide(item:ReviewItem,edited:Draft,note:string,decision:'approved'|'review'|'draft'|'delete') {
  setWorking(true);setMessage('');const next=filtered[index+1]?.key??filtered[index-1]?.key??'';
  let deleted:Draft|undefined;
  try {
   await commit(old=>{
    if(decision!=='delete')return saveReview(old,item,edited,note,decision);
    const result=deleteReview(old,item,edited,note);deleted=result.workspaces[item.workspaceId].drafts.find(d=>d.id===item.draft.id);return result;
   });
   setDirty(false);if(decision!=='draft')setActive(next);
   if(deleted)setUndo({workspaceId:item.workspaceId,draft:deleted});
   setMessage(decision==='approved'?'Onaylandı; mobil yayın yapılmadı.':decision==='review'?'Notunla birlikte düzenleme kuyruğuna gönderildi.':decision==='delete'?'Soru listeden ve yayın seçiminden çıkarıldı. Geri alabilir veya gelişmiş editörden arşivden çıkarabilirsin.':'Düzenleme / not kaydedildi.');
  }catch(e){setMessage(`Kaydedilemedi: ${String(e)}`);}finally{setWorking(false);}
 }
 async function undoDelete(){
  if(!undo)return;setWorking(true);setMessage('');
  try{await commit(old=>restoreReview(old,undo.workspaceId,undo.draft));setActive(JSON.stringify([undo.workspaceId,undo.draft.id]));setUndo(null);setMessage('Silme geri alındı; soru ve notları korundu.');}catch(e){setMessage(`Geri alınamadı: ${String(e)}`);}finally{setWorking(false);}
 }
 return <section className="review-desk" aria-label="Soru kontrol merkezi">
  <div className="review-topbar">
   <div className="review-metrics" aria-label="Soru durumları"><button disabled={locked} aria-pressed={status==='all'} onClick={()=>filter({...allReviewFilters})}>Tüm aktif sorular <strong>{items.length}</strong></button>{(['draft','review','approved'] as const).map(s=><button disabled={locked} aria-pressed={status===s} key={s} onClick={()=>filter({...allReviewFilters,status:s})}>{labels[s]} <strong>{items.filter(i=>i.draft.status===s).length}</strong></button>)}</div>
   <div className="review-tools"><details className="review-guide"><summary>Kısa rehber</summary><div><p>Kaynak, tek doğru cevap, açıklama ve dili incele. Uygunsa Onayla. Emin değilsen not yazıp düzenlenmesi için gönder.</p><p>Silme geri alınabilir. Onay yalnız editör kararıdır; mobil yayın yapmaz.</p></div></details><button onClick={onBackup} disabled={locked}>Yedek indir</button>{missing.length>0&&<button disabled={locked||dirty} title={`${preparedTotal} etkinlik; ${missing.length} eksik paket`} onClick={()=>void loadPrepared()}>Eksik paketleri ekle ({missing.length})</button>}</div>
  </div>
  <div className={`review-filterbar${filterOpen?' open':''}`}><button className="review-filter-toggle" disabled={locked} aria-expanded={filterOpen} onClick={()=>setFilterOpen(v=>!v)}>Filtreler {filterOpen?'↑':'↓'}</button><div className="review-filters">
   <label>Ders<select disabled={locked} value={course} onChange={e=>filter({course:e.target.value,workspace:''})}><option value="">Bütün dersler</option>{[...new Set(items.map(i=>i.course))].map(c=><option key={c}>{c}</option>)}</select></label>
   <label>Konu / paket<select disabled={locked} value={workspace} onChange={e=>filter({workspace:e.target.value})}><option value="">Bütün paketler</option>{Object.entries(library.workspaces).filter(([id,w])=>(!course||w.course===course)&&items.some(i=>i.workspaceId===id)).map(([id,w])=><option key={id} value={id}>{w.topic} / {w.subtopic}</option>)}</select></label>
   <label>Öğrenme modu<select disabled={locked} value={mode} onChange={e=>filter({mode:e.target.value})}><option value="">Altı modun tamamı</option>{Object.entries(productionModes).map(([key,m])=><option key={key} value={key}>{m.label}</option>)}</select></label>
   <label>Durum<select disabled={locked} value={status} onChange={e=>filter({status:e.target.value})}><option value="pending">Onay bekleyenler</option><option value="draft">Kontrol bekliyor</option><option value="review">Düzenleme bekliyor</option><option value="approved">Yayına hazır</option><option value="all">Hepsi</option></select></label>
   <label>Ara<input disabled={locked} value={search} onChange={e=>filter({search:e.target.value})} placeholder="Soru, cevap, madde veya not"/></label>
  </div></div>
  <div className="review-count"><span>{index<0?0:index+1} / {filtered.length} soru · {archived} arşivde</span><span role="status">{message||'Kaldığın soru hatırlanır. Kararların otomatik kaydedilir.'}</span>{undo&&<button disabled={locked||dirty} onClick={()=>void undoDelete()}>Son silmeyi geri al</button>}</div>
  {!current?<section className="card empty review-empty" aria-label="Soru listesi yardımı">
   <h3>{emptyReason==='filtered'?'Sorular var; mevcut filtrede görünmüyor.':emptyReason==='inactive'?'Gösterilecek aktif soru yok.':'Bu tarayıcıdaki soru kütüphanesi boş.'}</h3>
   {emptyReason==='filtered'?<><p>Kütüphanede {items.length} aktif soru bulunuyor. Onaylı sorular “Onay bekleyenler” filtresinde gösterilmez; kayıtların silindiği anlamına gelmez.</p><button disabled={locked} onClick={()=>filter({...allReviewFilters})}>Filtreleri temizle ve tüm soruları göster</button></>:<>
    <p>{emptyReason==='inactive'?'Kayıtlar var fakat arşivlenmiş veya ayrı dil revizyonu çalışma alanında. Hazır paketleri tekrar eklemek mevcut arşivleri ve silme kararlarını sıfırlamaz.':'Hazırlanan içerikler proje içinde bulunuyor, ancak bu tarayıcının yerel kütüphanesine henüz eklenmemiş.'}</p>
    <p>Giriş yapman gerekmez. Şu an kullanılan kayıt adresi: <code>{storageOrigin}</code>. Önceki onaylarını ve notlarını arıyorsan kontrol yaptığın tarayıcı/profili ve adresi kullan. <code>localhost</code> ile <code>127.0.0.1</code> ayrı kayıt alanlarıdır.</p>
    <p>Yeni taslakları eklemek eski bir tarayıcıdaki onayları geri getirmez. Önceki kütüphane yedeğin varsa onu yükle; site verilerini temizleme.</p>
    <div className="toolbar">{missing.length>0&&<button className="primary" disabled={locked||dirty} onClick={()=>void loadPrepared()}>Hazırlanan {missing.reduce((n,p)=>n+p.count,0)} taslağı ekle</button>}<button disabled={locked||dirty} onClick={onLibrary}>Kütüphane / yedek yükleme</button></div>
   </>}
  </section>:<div className="review-layout">
   <aside className="review-queue" aria-label="İnceleme sırası"><h3>İnceleme sırası <span>{index+1}/{filtered.length}</span></h3><div>{filtered.slice(Math.max(0,index-5),Math.max(0,index-5)+18).map(i=><button disabled={locked} key={i.key} aria-current={i.key===current.key?'true':undefined} className={i.key===current.key?'active':''} onClick={()=>navigate(()=>setActive(i.key))}><span>{productionModes[modeOf(i.draft)].label} · {labels[i.draft.status]}</span><strong>{i.draft.prompt}</strong>{i.draft.editorialReview?.note&&<em>Not var</em>}</button>)}</div></aside>
   <ReviewEditor key={`${current.key}:${editorVersion}:${library.revision}`} item={current} peers={items.map(i=>i.draft)} locked={locked} onDirty={setDirty} onSave={(d,n,s)=>decide(current,d,n,s)} onPrevious={()=>navigate(()=>setActive(filtered[index-1]?.key??current.key))} onNext={()=>navigate(()=>setActive(filtered[index+1]?.key??current.key))} previous={index>0} next={index<filtered.length-1}/>
  </div>}
 </section>;
}

function ReviewEditor({item,peers,locked,onDirty,onSave,onPrevious,onNext,previous,next}:{item:ReviewItem;peers:Draft[];locked:boolean;onDirty:(dirty:boolean)=>void;onSave:(d:Draft,n:string,s:'approved'|'review'|'draft'|'delete')=>Promise<void>;onPrevious:()=>void;onNext:()=>void;previous:boolean;next:boolean}) {
 const [edited,setEdited]=useState(()=>structuredClone(item.draft));
 const [note,setNote]=useState(item.draft.editorialReview?.note??'');const [editing,setEditing]=useState(false);
 const changed=contentSnapshot(edited)!==contentSnapshot(item.draft);
 const dirty=changed||note!==(item.draft.editorialReview?.note??'');
 useEffect(()=>{onDirty(dirty);return()=>onDirty(false);},[dirty,onDirty]);
 const blockers=reviewBlockers(edited,peers);const advisory=examStyleWarnings(edited);
 function patch(value:Partial<Draft>){setEdited(d=>({...d,...value}));}
 const url=sourceLink(edited.source.location);const pdfUrl=suppliedSourceLink(edited.source.title,edited.sourceReference,edited.source.location);const revision=suggestedRevision(edited);const evidence=relevantEvidence(item.workspace,edited);
 const answer=edited.kind==='true_false'?(edited.answer==='true'?'Doğru':edited.answer==='false'?'Yanlış':edited.answer):edited.answer;
 return <article className="review-editor">
  <div className="review-navigation"><button disabled={locked||!previous} onClick={onPrevious}>← Önceki</button><span className={`badge ${item.draft.status}`}>{labels[item.draft.status]}</span><span className="review-context">{productionModes[modeOf(edited)].label} · {edited.difficulty?levelNames[edited.difficulty]:'Seviye eksik'}</span><button disabled={locked||!next} onClick={onNext}>Sonraki →</button></div>
  <div className="review-panels">
   <section className="card review-question" aria-label="Soru ve cevap"><small>{item.course} / {item.topic}</small><h2>{edited.prompt}</h2>
    {edited.options.length>0?<ol className="review-options" type="A">{edited.options.map((o,i)=><li key={i} className={o===edited.answer?'correct':''}><span>{o}</span>{o===edited.answer&&<strong aria-label="Doğru cevap">✓</strong>}</li>)}</ol>:<div className="review-answer"><small>DOĞRU YANIT / ARKA YÜZ</small><p>{answer}</p></div>}
    <div className="review-explanation"><h3>Açıklama</h3><p>{edited.explanation||'Açıklama eksik.'}</p></div>
   </section>
   <aside className="card review-detail">
    <div className="review-detail-tabs"><button disabled={locked} className={!editing?'selected':''} onClick={()=>setEditing(false)}>Kaynak</button><button disabled={locked} className={editing?'selected':''} onClick={()=>setEditing(true)}>Soruyu / cevabı düzenle</button></div>
    <div className="review-detail-content" key={editing?'edit':'source'}>
     <EditorSuggestion draft={item.draft} disabled={locked||dirty} onPreview={d=>{patch(d);setEditing(true);}}/>
     {editing?<div className="review-edit-fields">
      {revision&&<button disabled={locked} onClick={()=>patch(revision)}>Hazır beş seçenekli dil revizyonunu kullan</button>}
      <label>Soru metni<textarea disabled={locked} value={edited.prompt} onChange={e=>patch({prompt:e.target.value})}/></label>
      {edited.options.map((o,i)=><label key={i}>{String.fromCharCode(65+i)} seçeneği<div className="review-option-edit"><input disabled={locked} value={o} onChange={e=>patch({options:edited.options.map((x,n)=>n===i?e.target.value:x),answer:edited.answer===o?e.target.value:edited.answer})}/><button disabled={locked} type="button" aria-label={`${String.fromCharCode(65+i)} seçeneğini kaldır`} onClick={()=>patch({options:edited.options.filter((_,n)=>n!==i),answer:edited.answer===o?'':edited.answer})}>×</button></div></label>)}
      {(edited.kind==='single_choice'||edited.kind==='fill_blank')&&<button disabled={locked||edited.options.length>9} type="button" onClick={()=>patch({options:[...edited.options,'']})}>Seçenek ekle</button>}
      <label>Doğru cevap{edited.options.length?<select disabled={locked} value={edited.answer} onChange={e=>patch({answer:e.target.value})}>{!edited.options.includes(edited.answer)&&<option value={edited.answer}>{edited.answer||'Cevap seç'}</option>}{edited.options.map((o,i)=><option value={o} key={i}>{String.fromCharCode(65+i)} · {o}</option>)}</select>:edited.kind==='true_false'?<select disabled={locked} value={edited.answer} onChange={e=>patch({answer:e.target.value})}><option value="true">Doğru</option><option value="false">Yanlış</option></select>:<textarea disabled={locked} value={edited.answer} onChange={e=>patch({answer:e.target.value})}/>}</label>
      <label>Açıklama<textarea disabled={locked} value={edited.explanation} onChange={e=>patch({explanation:e.target.value})}/></label>
      <label>Seviye<select disabled={locked} value={edited.difficulty??''} onChange={e=>patch({difficulty:e.target.value?Number(e.target.value) as 1|2|3:undefined})}><option value="">Seçilmedi</option>{Object.entries(levelNames).map(([k,v])=><option key={k} value={k}>{v}</option>)}</select></label>
      <label>Öğrenme modu<select disabled={locked} value={modeOf(edited)} onChange={e=>patch({productionMode:e.target.value as Draft['productionMode']})}>{Object.entries(productionModes).filter(([,m])=>m.kind===edited.kind).map(([k,m])=><option key={k} value={k}>{m.label}</option>)}</select></label>
      <label>Kazanım<textarea disabled={locked} maxLength={2000} value={edited.learningObjective??''} onChange={e=>patch({learningObjective:e.target.value})}/></label>
      <label>Madde / bölüm dayanağı<input disabled={locked} maxLength={2000} value={edited.sourceReference??''} onChange={e=>patch({sourceReference:e.target.value})}/></label>
      <label>Kaynak konumu<input disabled={locked} value={edited.source.location} onChange={e=>patch({source:{...edited.source,location:e.target.value}})}/></label>
      <label>Kaynak adı<input disabled={locked} value={edited.source.title} onChange={e=>patch({source:{...edited.source,title:e.target.value}})}/></label>
      <label>Kaynağa erişim tarihi<input type="date" disabled={locked} value={edited.source.checkedAt} onChange={e=>patch({source:{...edited.source,checkedAt:e.target.value}})}/></label>
     </div>:<section className="review-evidence"><div className="toolbar"><h3>Kaynak ve kapsam</h3>{pdfUrl&&<a target="_blank" rel="noreferrer" href={pdfUrl}>Verdiğin PDF’yi aç ↗</a>}{url&&<a target="_blank" rel="noreferrer" href={url}>Resmî kaynağı aç ↗</a>}</div><p><strong>{edited.source.title}</strong><br/>{edited.sourceReference||edited.source.location}</p><p className="muted">Erişim: {edited.source.checkedAt||'Eksik'} · {item.subtopic}</p>{evidence&&<div className="review-explanation"><h3>İlgili kaynak kesiti</h3><p>{evidence}</p></div>}<details><summary>Kazanım ve kaynak özeti</summary><p>{edited.learningObjective||'Kazanım eksik.'}</p><p>{item.workspace.summary}</p><pre>{item.workspace.source.text}</pre></details><p className="muted">Editoryal özet olabilir; asıl belgeyle karşılaştır.</p>{revision&&<button disabled={locked} onClick={()=>{patch(revision);setEditing(true);}}>Hazır beş seçenekli dil revizyonunu kullan</button>}</section>}
     {(blockers.length>0||advisory.length>0)&&<section className="review-warnings">{blockers.length>0&&<><strong>Onaydan önce düzelt ({blockers.length})</strong><ul>{blockers.map(t=><li key={t}>{t}</li>)}</ul></>}{advisory.length>0&&<details><summary>Yazım önerileri ({advisory.length})</summary><ul>{advisory.map(t=><li key={t}>{t}</li>)}</ul></details>}</section>}
    </div>
   </aside>
  </div>
  <section className="review-decision" aria-label="Karar ve not">
   <label>Editör notu<textarea disabled={locked} maxLength={4000} value={note} onChange={e=>setNote(e.target.value)} placeholder="Düzenleme isteğini buraya yaz. Önceki notların korunur."/></label>
   <div className="review-decision-buttons"><div className="review-actions"><button className="review-delete" disabled={locked} onClick={()=>void onSave(edited,note,'delete')}>Sil</button><button disabled={locked||!note.trim()} title={!note.trim()?'Önce bir düzenleme notu yaz.':undefined} onClick={()=>void onSave(edited,note,'review')}>Düzenlenmesi için gönder</button><button className="primary" disabled={locked||blockers.length>0} onClick={()=>void onSave(edited,note,'approved')}>{locked?'Kaydediliyor…':'Onayla'}</button></div>
    <div className="review-save-row">{dirty&&<button disabled={locked} onClick={()=>void onSave(edited,note,'draft')}>Düzenlemeyi / notu kaydet</button>}<span>{changed?'Değişiklikler kararınla birlikte kaydedilir.':currentReview(item.draft)?.reviewedAt?`Son onay: ${new Date(currentReview(item.draft)!.reviewedAt).toLocaleDateString('tr-TR')}`:'Onay = yayına hazır. Mobil yayın yapılmaz.'}</span></div>
   </div>
  </section>
 </article>;
}

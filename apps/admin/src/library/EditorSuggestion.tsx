import type { Draft } from '../editorial';
import { editorProposal, hasDeletionNote, proposedDraft } from '../content/editor-proposals-20261013';

export default function EditorSuggestion({draft,disabled,onPreview}:{draft:Draft;disabled:boolean;onPreview:(d:Draft)=>void}) {
  const proposal=editorProposal(draft);
  if(hasDeletionNote(draft))return <p className="editor-suggestion-note">Notunda silme isteği var. Bu soru için yeni metin önerilmedi. Aşağıdaki <strong>Sil</strong> düğmesi soruyu geri alınabilir şekilde arşivler.</p>;
  if(!proposal)return null;
  const preview=proposedDraft(draft,proposal);
  return <details className="editor-suggestion">
    <summary>Notuna göre düzeltme hazır</summary>
    <p>{proposal.reason}</p>
    <h3>Önerilen metin</h3><p>{preview.prompt}</p>
    {preview.options.length>0&&<ol type="A">{preview.options.map((o,i)=><li key={i}>{o}{o===preview.answer?' ✓':''}</li>)}</ol>}
    <p><strong>Açıklama:</strong> {preview.explanation}</p>
    <p><a href={proposal.sourceUrl} target="_blank" rel="noreferrer">Dayanak kaynağı aç ↗</a></p>
    <button disabled={disabled} onClick={()=>onPreview(preview)}>Öneriyi düzenleme alanına al</button>
    <p className="muted">Önizleme kaydetmez ve onaylamaz. Metni inceleyip Onayla veya Düzenlemeyi / notu kaydet ile karar ver. Notun korunur.</p>
  </details>;
}

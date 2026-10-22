import { useState } from 'react';
import { parseBackup, readRecoveryWorkspace, restoreWorkspace } from './editorial';
import type { Workspace } from './editorial';

export function downloadBackup(w: Workspace) {
  const url = URL.createObjectURL(new Blob([JSON.stringify(w, null, 2)], { type: 'application/json' }));
  const a = document.createElement('a');
  a.href = url; a.download = `atolye-yedek-${new Date().toISOString().replace(/[:.]/g, '-')}.json`; a.click();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}

export default function BackupControls({ workspace, disabled, onRestore, onMessage, restoreManaged, readManagedRecovery }: {
  workspace: Workspace; disabled: boolean; onRestore: (w: Workspace) => void; onMessage: (message: string) => void;
  restoreManaged?: (w: Workspace) => Promise<void>; readManagedRecovery?: () => Promise<Workspace | null>;
}) {
  const [candidate, setCandidate] = useState<Workspace | null>(null);
  const [busy, setBusy] = useState(false);
  async function load(file?: File) {
    if (!file) return;
    setCandidate(null); setBusy(true);
    try {
      if (file.size > 20 * 1024 * 1024) throw new Error('Yedek en fazla 20 MB olabilir.');
      setCandidate(parseBackup(await file.text()));
    } catch (e) { onMessage(`Yedek açılamadı; mevcut içerikler değiştirilmedi. ${String(e)}`); }
    finally { setBusy(false); }
  }
  async function restore() {
    if (!candidate || disabled) return;
    if (!window.confirm('Bu yedek mevcut çalışma alanının yerini alacak. Önce mevcut çalışman indirilecek; ayrıca tarayıcıda bir kurtarma kopyası tutulacak. Devam edilsin mi?')) return;
    setBusy(true);
    try {
      downloadBackup(workspace);
      if (restoreManaged) await restoreManaged(candidate); else await restoreWorkspace(candidate);
      onRestore(candidate); setCandidate(null);
      onMessage('Yedek geri yüklendi. Önceki çalışma kurtarma kopyasında saklandı.');
    } catch (e) { onMessage(`Geri yüklenemedi; mevcut çalışma korundu. ${String(e)}`); }
    finally { setBusy(false); }
  }
  return <section className="card" aria-label="Yedekleme ve kurtarma">
    <h2>Çalışmanı güvenceye al</h2>
    <p className="muted">Yedek yalnızca dosyayı indirince tarayıcı dışında korunur. JSON yanıtı değil, atölye yedeği seçmelisin. Geri yükleme içeriği birleştirmez.</p>
    <div className="toolbar">
      <button onClick={() => downloadBackup(workspace)}>Güncel yedeği indir</button>
      <label className="file-button">Yedek dosyası seç<input aria-label="Yedek dosyası seç" type="file" accept=".json,application/json" disabled={busy || disabled} onChange={e => { void load(e.target.files?.[0]); e.target.value = ''; }}/></label>
      <button disabled={busy || disabled} onClick={async () => {
        setBusy(true); setCandidate(null);
        try { const previous = await (readManagedRecovery ? readManagedRecovery() : readRecoveryWorkspace()); if (previous) setCandidate(previous); else onMessage('Henüz bir geri yükleme öncesi kurtarma kopyası yok.'); }
        catch (e) { onMessage(`Kurtarma kopyası açılamadı: ${String(e)}`); }
        finally { setBusy(false); }
      }}>Önceki çalışmayı kurtar</button>
    </div>
    {candidate && <div className="notice"><div><strong>Geri yükleme önizlemesi</strong><p>{candidate.course} / {candidate.topic} / {candidate.subtopic}</p><p>{candidate.drafts.length} soru · {candidate.drafts.filter(d => d.status === 'approved').length} onaylı · {candidate.access === 'free' ? 'Ücretsiz' : 'Premium'}</p><button disabled={busy || disabled} onClick={() => void restore()}>Bu yedeği geri yükle</button> <button disabled={busy} onClick={() => setCandidate(null)}>Vazgeç</button></div></div>}
  </section>;
}

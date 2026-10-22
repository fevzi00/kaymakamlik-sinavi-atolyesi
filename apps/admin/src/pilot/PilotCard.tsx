import { downloadBackup } from '../BackupControls';
import { constitutionPilot } from './constitution';

export default function PilotCard() {
  return <section className="card" aria-label="Anayasa pilot içerikleri">
    <small>37A İLE SEÇİLEN PİLOT · İNCELEME BEKLİYOR</small>
    <h2>Anayasanın temel ilkeleri</h2>
    <p>1–11. maddeler · 10 çoktan seçmeli · 5 doğru/yanlış · 5 boşluk doldurma · 5 bilgi kartı</p>
    <p>AYM metnine dayalı kısa özet, kavramlar ve madde referanslı 25 taslak. Mevzuat Bilgi Sistemi çapraz kontrolü erişim hatası nedeniyle bekliyor. Hiçbir soru onaylı veya yayında değil.</p>
    <button className="primary" onClick={() => downloadBackup(constitutionPilot())}>25 taslaklık pilot yedeğini indir</button>
    <p className="muted">Mevcut çalışman değiştirilmez. İndirdiğin dosyayı yedekleme bölümünden önizleyip geri yükleyebilirsin. Geri yükleme, mevcut alanın yerini alır ve önceki çalışmayı kurtarma kopyasında saklar.</p>
  </section>;
}

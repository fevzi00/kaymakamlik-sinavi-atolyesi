import { downloadBackup } from '../BackupControls';
import { constitutionProduction, sourceReviewNote, sourceUrl } from './constitution';
import { constitutionStyleRevision } from './constitution-style-revision';
import { fundamentalRightsPackage } from './fundamental-rights';
import { provincialAdministrationPackage, provinceSpec } from './provincial-administration';
import { municipalAdministrationPackage, municipalSpec } from './municipal-administration';
import type { AdministrationPackageKey } from './installPackage';
import { administrativeFoundationsPackage, foundationsSpec } from './administrative-foundations';
import { legislaturePackage, legislatureSpec } from './legislature';
import { municipalOversightPackage, oversightSpec } from './municipal-oversight';
import { executivePackage, executiveSpec } from './executive';
import { judiciaryPackage, judiciarySpec } from './judiciary';
import { specialProvincePackage, specialProvinceSpec } from './special-provincial-administration';
import { economicsPackage, economicsSpec } from './economics-foundations';
import { historyPackage, historySpec } from './national-struggle';
import { populationPackage, populationSpec } from './population-indicators';
import { tradePackage, tradeSpec } from './trade-exchange';
import { historyStatePackage, historyStateSpec } from './national-struggle-state';
import { migrationLaborPackage, migrationLaborSpec } from './migration-labor';
import { incomePackage, incomeSpec } from './national-income';
import { westernPackage, westernSpec } from './western-front';
import { urbanPackage, urbanSpec } from './urban-development';
import { productionCostsPackage, productionCostsSpec } from './production-costs';

export function AdministrationContentCards({ onOpen, disabled = false }: { onOpen?: (key: AdministrationPackageKey) => void; disabled?: boolean }) {
  return <>{([
    { key: 'productionCosts', label: 'Ekonomi · Üretim, maliyet ve firma kararları', description: '60 yeni taslak: marjinal ürün, maliyet fonksiyonları, açık–örtük maliyet, fiyat alıcılığı, kâr ve kısa dönem durdurma. Önermeler, metin tabloları ve özgün hesaplı olaylar; altı modda onar etkinlik.', spec: productionCostsSpec, build: productionCostsPackage },
    { key: 'income', label: 'Ekonomi · Millî gelir', description: '60 yeni taslak: GSYH, katma değer, ürün vergileri, harcama hesabı, nominal–reel ayrımı ve kişi başına hasıla. Altı modda onar etkinlik; sayılar varsayımsal.', spec: incomeSpec, build: incomePackage },
    { key: 'western', label: 'Tarih · Batı Cephesi', description: '60 yeni taslak: İnönü muharebeleri, geri çekilme, Başkomutanlık, Tekâlif-i Milliye, Sakarya ve Büyük Taarruz. Altı modda onar etkinlik; bütün cepheleri kapsamaz.', spec: westernSpec, build: westernPackage },
    { key: 'urban', label: 'Sosyoekonomik yapı · Kentleşme ve kalkınma', description: '60 yeni taslak: kent-kır sınıfları, mekânsal birimler, nüfus/alan payları, plan dönemleri ve bölgesel farklılaşma. Altı modda onar etkinlik; plan kapsamı resmî OKA özetleriyle sınırlı.', spec: urbanSpec, build: urbanPackage },
    { key: 'trade', label: 'Ekonomi · Dış ticaret ve kur', description: '60 yeni taslak: ihracat, ithalat, mal ticaret dengesi, kur kotasyonu, para dönüşümü ve döviz arz-talebi. Altı modda onar etkinlik; tutarlar varsayımsal.', spec: tradeSpec, build: tradePackage },
    { key: 'historyState', label: 'Tarih · TBMM ve antlaşmalar', description: '60 yeni taslak: Misakımillî, TBMM, Meclis hükümeti ve Gümrü’den Lozan’a diplomasi. Taraflar, kronoloji ve sonuçlar; altı modda onar etkinlik.', spec: historyStateSpec, build: historyStatePackage },
    { key: 'migrationLabor', label: 'Sosyoekonomik yapı · Göç ve işgücü', description: '60 yeni taslak: iç göç, net göç hızı, işgücü sınıfları, işsizlik, katılım ve istihdam oranları. Altı modda onar etkinlik; doğrudan TÜİK metaveri karşılaştırması bekliyor.', spec: migrationLaborSpec, build: migrationLaborPackage },
    { key: 'economics', label: 'Ekonomi · Arz, talep ve fiyatlar', description: '60 yeni taslak: piyasa dengesi, talep ve arz kaymaları, enflasyon, dezenflasyon ve deflasyon. Altı modda onar etkinlik; sayısal örnekler varsayımsal.', spec: economicsSpec, build: economicsPackage },
    { key: 'history', label: 'Tarih · Millî Mücadele hazırlığı', description: '60 yeni taslak: Samsun, Havza, Amasya, Erzurum ve Sivas. Kronoloji, kararların amaçları ve millî örgütlenme. Altı modda onar etkinlik.', spec: historySpec, build: historyPackage },
    { key: 'population', label: 'Sosyoekonomik yapı · Nüfus göstergeleri', description: '60 yeni taslak: 2025 ADNKS, referans yılı, yaş grupları, yoğunluk, ortanca, hanehalkı, bağımlılık oranları ve İBBS. Altı modda onar etkinlik; doğrudan bülten karşılaştırması bekliyor.', spec: populationSpec, build: populationPackage },
    { key: 'executive', label: 'Cumhurbaşkanlığı', description: '60 yeni taslak: adaylık, seçim, vekâlet, kararname–kanun ilişkisi, bakanlar ve OHAL. Altı modda onar etkinlik.', spec: executiveSpec, build: executivePackage },
    { key: 'judiciary', label: 'Yargı ve anayasa yargısı', description: '60 yeni taslak: bağımsızlık, hâkimlik teminatı, AYM, norm denetimi, bireysel başvuru ve iptal kararları. Altı modda onar etkinlik.', spec: judiciarySpec, build: judiciaryPackage },
    { key: 'specialProvince', label: 'İl özel idaresi', description: '60 yeni taslak: meclis, encümen, vali, toplantılar, komisyonlar, denetim ve stratejik plan. 5302 sayılı Kanun’un seçilmiş hükümleri; büyükşehir rejimini kapsamaz.', spec: specialProvinceSpec, build: specialProvincePackage },
    { key: 'legislature', label: 'Yasama', description: '60 yeni taslak: seçimler, milletvekilliği, dokunulmazlık, kanunlar ve andlaşmalar. Altı modda onar etkinlik.', spec: legislatureSpec, build: legislaturePackage },
    { key: 'foundations', label: 'İdarenin anayasal temelleri', description: '60 yeni taslak: idari teşkilat, yönetmelikler, yargısal denetim, mahallî idareler ve vesayet. Altı modda onar etkinlik.', spec: foundationsSpec, build: administrativeFoundationsPackage },
    { key: 'oversight', label: 'Belediye · Komisyonlar ve denetim', description: '60 yeni taslak: başkanlık divanı, olağanüstü toplantı, komisyonlar, gensoru, çıkar çatışması ve üyelik. İlk paketten ayrı; altı modda onar etkinlik.', spec: oversightSpec, build: municipalOversightPackage },
    { key: 'province', label: 'İl–ilçe idaresi', description: 'Vali ve kaymakamın sıfatları, yetki genişliği, yazışma yolları ve görev ilişkileri.', spec: provinceSpec, build: provincialAdministrationPackage },
    { key: 'municipal', label: 'Belediye', description: 'Organlar, hemşehrilik, bütçe görevleri, toplantı ve karar yeter sayıları, kararların kesinleşmesi.', spec: municipalSpec, build: municipalAdministrationPackage },
  ] as const).map(p => <section key={p.key} className="card" aria-label={`${p.label} yeni içerik paketi`}>
    <small>KAYNAKLI TASLAK PAKETİ · ALTI ÖĞRENME MODU</small>
    <h2>{p.label}: {Object.values(p.spec.rows).reduce((n, rows) => n + rows.length, 0)} taslak</h2><p>{p.description}</p>
    <div className="toolbar">{onOpen && <button className="primary" disabled={disabled} onClick={() => onOpen(p.key)}>{p.label} taslaklarını aç</button>}
      <button onClick={() => downloadBackup(p.build())}>{p.label} yedeğini indir</button>
      <a href={p.spec.url} target="_blank" rel="noreferrer">Kaynak ↗</a>
    </div>
    <p className="muted">{p.spec.reviewNote}</p>
    <p className="muted">Ayrı çalışma alanı açılır; tekrar açmak düzenlemeleri sıfırlamaz. Etkinlik sayısı ayrı bilgi sayısı değildir. Mobil yayın yapılmaz.</p>
  </section>)}</>;
}

export function RightsContentCard({ onOpen, disabled = false }: { onOpen?: () => void; disabled?: boolean }) {
  return <section className="card" aria-label="Temel haklar yeni içerik paketi"><small>YENİ KAPSAM · MADDE 12–16</small>
    <h2>Temel haklar: 30 yeni taslak</h2><p>Hakların niteliği, sınırlama, kötüye kullanım, durdurma ve yabancıların durumu. Altı modda beşer etkinlik. Kaynak: 9 Ekim 2026’da okunan AYM metni; ikinci resmî kaynak ve kullanıcı kontrolü bekler.</p>
    <div className="toolbar">{onOpen && <button className="primary" disabled={disabled} onClick={onOpen}>30 temel haklar taslağını aç</button>}<button onClick={() => downloadBackup(fundamentalRightsPackage())}>Temel haklar yedeğini indir</button></div>
    <p className="muted">Önceki 1–11. madde paketinden ayrı kapsam. Aynı beş kazanım farklı yöntemlerle çalıştırılır; 30 ayrı hüküm iddiası yoktur. İlk parti hedefi inceleme sonrası genişletilecek. Mevcut kayıtlar değişmez, yeniden açmak düzenlemeleri sıfırlamaz.</p>
  </section>;
}

export function StyleRevisionCard({ onOpen, disabled = false }: { onOpen?: () => void; disabled?: boolean }) {
  return <section className="card" aria-label="Sınav dili revizyonu"><small>REVİZYON 02 · YENİ SORU SAYISINA EKLENMEZ</small>
    <h2>40 soruda sınav dili revizyonu</h2><p>20 çoktan seçmeli + 20 Karar Pusulası sorusu yeniden yazıldı. Beş seçenek, nesnel soru kökü ve hukuki kavram ayrımı. Gerçek sorular kopyalanmadı. Diğer 80 etkinliğin bu sürümde revize edildiği iddia edilmez.</p>
    <div className="toolbar">{onOpen && <button className="primary" disabled={disabled} onClick={onOpen}>40 soruluk dil revizyonunu aç</button>}<button onClick={() => downloadBackup(constitutionStyleRevision())}>Revizyon yedeğini indir</button></div>
    <p className="muted">Ayrı çalışma alanı açılır; eski paket ve editör değişiklikleri korunur. Bu kayıtlar önceki 40 sorunun alternatif sürümleridir, birlikte yayımlanmaz. Kullanıcı incelemesi bekler; otomatik yayın yoktur.</p>
  </section>;
}

export default function PreparedContentCard({ onOpen, disabled = false }: { onOpen?: () => void; disabled?: boolean }) {
  return <section className="card" aria-label="Hazır üretim paketi">
    <small>YENİ · KULLANICI İNCELEMESİ BEKLİYOR</small>
    <h2>120 taslak hazır: Anayasa / Genel esaslar</h2>
    <p>20 çoktan seçmeli · 20 doğru/yanlış · 20 seçenekli boşluk · 20 bilgi kartı · 20 Önce Hatırla · 20 Karar Pusulası.</p>
    <p>{sourceReviewNote}</p>
    <div className="toolbar">{onOpen && <button className="primary" disabled={disabled} onClick={onOpen}>120 taslağı ayrı çalışma alanında aç</button>}
      <button onClick={() => downloadBackup(constitutionProduction())}>120 taslağın yedeğini indir</button>
      <a href={sourceUrl} target="_blank" rel="noreferrer">Resmî kaynak ↗</a>
    </div>
    <p className="muted">İlk açılışta ayrı alt konu eklenir; mevcut çalışmalar korunur. Tekrar açmak düzenlemelerini sıfırlamaz. Hiçbiri onaylı veya mobil uygulamada yayında değildir. İçerik masasında soruya tıklayarak inceleyebilirsin.</p>
  </section>;
}

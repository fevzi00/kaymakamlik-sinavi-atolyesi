# Panele erişim ve ilk gerçek üretim paketi

**13 Ekim ortak kayıt güncellemesi:** Sağdaki panel ile normal tarayıcı artık `npm.cmd run dev` sunucusundaki aynı dosyayı kullanır. Üstte **Ortak kayıt** görünür. Eski tarayıcı kopyaları silinmeden yedeklendi; sıfır onaylı taslak kopyası 368 onayı sıfırlamaz. [Çalışma ve yedekleme kuralları](shared-admin-library.md). Aşağıdaki eski tarayıcıya özel kayıt açıklamaları yalnız ortak servisi kullanmayan üretim/önizleme sürümü için geçerlidir.

**13 Ekim kurtarma ve sadeleştirme:** 12 Ekim kütüphane yedeğinden 368 onay, 18 düzenleme talebi, 776 aktif taslak ve 20 arşiv kaydı geri getirildi. [Kurtarma kaydı](content-recovery-2026-10-13.md). Panel giriş gerektirmez; eski bulut paneline geçiş kaldırıldı. Ana menü **Soru kontrolü**, **Mobil aktarım**, **Yedekler**. Üretim ve konu araçları kapalı **İçerik araçları** menüsünde. Varsayılan kuyruk yalnız kontrol bekleyenleri gösterir; diğer durumlara üstteki sayaçlardan geçilir. Kaldığın soru aynı tarayıcıda kapatıp açınca da hatırlanır.

**Soru listesi boşsa:** Kayıtlar olup filtrede gizlenmişse **Filtreleri temizle ve tüm soruları göster** düğmesi çıkar. Bu tarayıcıda kütüphane boşsa **Hazırlanan 1182 taslağı ekle** görünür; taslaklar yalnız açık tıklamayla eklenir, onaylanmaz. Önceki kontrol/onay/notlarını arıyorsan önce aynı tarayıcı, profil ve adresi kontrol et veya **Kütüphane / yedek yükleme** ile kendi yedeğini yükle. Yeni taslak eklemek başka bir tarayıcıdaki eski kararları geri getirmez. Arşivlenen mevcut sorular paketi yeniden açmakla geri getirilmez. Site verilerini temizleme.

**12 Ekim mobil aktarım güncellemesi:** Onayladığın soruları sol menüde **Mobil aktarım** bölümünden seçip sürümlü JSON olarak indirebilirsin. Mobil uygulamada üstte **İçerik paketleri → Dosya seç → Paketi yükle**. İlk çalıştırmada uygulamayı tamamen yeniden başlat. Onaylar otomatik yayınlanmaz; bu yalnız yerel cihaz aktarımıdır. [Kısa kullanım ve güncelleme kuralları](mobile-content-publication.md).

**Son ekleme — 12 Ekim 2026:** **60 yeni taslak**: **Ekonomi · Üretim, maliyet ve firma kararları**. Yeni sınav dili rehberiyle önermeli, tablo ve hesaplı özgün sorular yazıldı; altı modda onar etkinlik. Hazırlanmış toplam **1182**, mod başına **197**. Soru kontrolünde **Eksik paketleri ekle**, ardından ilgili ders/konu filtresiyle aç. Onaylı/yayımlanmış sayı değildir. [Kapsam ve kaynak kontrolü](content-batch-production-costs.md). Aşağıdaki 11 Ekim sayımları önceki parti kaydıdır.

**2025 alan bilgisi referansı:** Kullanıcının verdiği 86 sayfalık önizleme dil/yapı açısından incelendi; 78 ayrı soru numarası gözlendi. [İnceleme ve üretim rehberi](kaymakam-2025-style-review.md) yeni üretim yönergelerine eklendi. Mevcut sorular, onaylar ve notlar değişmedi.

**12 Ekim 2026 kullanım güncellemesi:** Panel **Soru kontrolü** ekranıyla açılır. Soru, kaynak, not ve kararlar tek ekran düzenindedir; uzun metinler panel içinde kayar. Dört kutu kaldırıldı: **Onayla**, geri alınabilir **Sil**, notla **Düzenlenmesi için gönder**. Önceki onaylar, düzenlemeler ve notlar korunur. Onay mobil yayın değildir. [Kısa kontrol rehberi](question-review-guide.md).

Son ekleme (11 Ekim 2026): **180 yeni taslak**, üç ayrı 60'lık paket. Genel bakışta **Ekonomi · Millî gelir**, **Tarih · Batı Cephesi** ve **Sosyoekonomik yapı · Kentleşme ve kalkınma** kartlarını aç. Her pakette altı mod için onar etkinlik var; hazırlanmış banka toplamı **1122**, mod başına **187** oldu. Ekonomi, tarih ve sosyoekonomik yapı derslerinin her birinde üç paketle **180 etkinlik**, mod başına **30** bulunuyor. Bunlar taslak sayılarıdır; onaylı veya mobilde yayımlanmış içerik sayısı değildir. TÜİK kent-kır metaverisinin doğrudan karşılaştırması bekliyor; kalkınma bölümü yalnız resmî OKA özetlerinden hazırlanmıştır. [Yeni kapsam, kaynak ve sayım kaydı](content-batch-scope-expansion.md). Önceki parti [burada](content-batch-trade-labor.md).

Proje kökünde PowerShell:

```powershell
cd apps/admin
npm.cmd run dev -- --host 127.0.0.1 --port 5173 --strictPort
```

Tarayıcıda http://localhost:5173 adresini aç. Terminal çalışır durumda kalmalı. PowerShell betik politikası `npm.ps1` dosyasını engellerse yukarıdaki `npm.cmd` komutunu kullan; politikayı değiştirmek gerekmez. `node_modules` eksikse ilk kurulumda `npm.cmd ci` gerekir. Port doluysa mevcut sunucuyu kontrol et; otomatik başka porta geçilmez.

**Her zaman aynı tarayıcı ve aynı adresi kullan.** localhost ve 127.0.0.1 farklı yerel depolama alanlarıdır. Gizli sekme veya site verilerini silmek kayıplara neden olabilir; düzenli kütüphane yedeği indir. Panel internete yayımlanmış bir yönetim servisi değildir.

Genel bakış veya konu kütüphanesinde **120 taslağı ayrı çalışma alanında aç** düğmesini kullan. Bu düğme Anayasa Hukuku → Genel esaslar → 1–11. maddeler · Üretim paketi 01 altında ayrı bir çalışma oluşturur. Mevcut konular değişmez; tekrar açmak editör değişikliklerini, onaylarını, arşivlemelerini veya silmelerini sıfırlamaz.

İçerik masasında bir soruyu aç. Soru, cevap, seçenek, açıklama, önerilen seviye, hedef mod, kazanım ve madde dayanağını incele. Düzenleme onayı tekrar taslağa çevirir. Onaylamak henüz uygulamaya yayınlamak değildir.

## Yeni kaynak haritası ve temel haklar paketi

Paneli yenile. Genel bakış veya konu kütüphanesinde kaynak ve kazanım haritasını incele: 8 ders ve 24 başlık, kaynak durumuna göre filtrelenebilir. Kaynak bağlantısının bulunması ile ilgili hükümlerin doğrulanması ayrı gösterilir.

**30 temel haklar taslağını aç** düğmesi, Anayasa'nın 12–16. maddeleri için ayrı bir çalışma alanı oluşturur. Altı modun her birinde 5 taslak vardır. Bunlar önceki 1–11. madde paketinin revizyonları değildir. Tekrar açma mevcut düzenlemeleri ve onayları korur; yeni paket eski paketi değiştirmez.

Kaynak metni 9 Ekim 2026'da AYM'nin resmî Anayasa sayfasından okunmuştur. İkinci resmî kaynak karşılaştırması ve kullanıcı incelemesi bekler. Çoktan seçmeli sorular ve Karar Pusulası beş seçeneklidir; tüm kayıtlar başlangıçta taslaktır. 30 etkinlik, 30 ayrı hukuki hüküm anlamına gelmez. İçerikler mobil uygulamaya yayımlanmamıştır.

Kaynak & üretim bölümünde sabit 950 hedefi yoktur. Hedefleri kazanım kapsamına göre gerekçesiyle belirle. Boş hücre planlanmamış, 0 ise üretim yapılmayacak demektir. Eski çalışma alanlarına kendiliğinden hedef atanmaz.

## İl–ilçe idaresi ve belediye paketleri

Genel bakış veya konu kütüphanesindeki **İl–ilçe idaresi taslaklarını aç** ve **Belediye taslaklarını aç** düğmeleri iki ayrı ders/konu altında 36'şar taslak açar. Her pakette altı moddan altışar etkinlik vardır. İlk açılış ekler; tekrar açılış mevcut düzenlemeleri, onayları, arşivleri ve silmeleri korur. Yedek indirme düğmeleri kütüphaneye yükleme yapmadan hazırlanmış paketi indirir.

İl idaresi paketi seçili 5442 hükümleri; belediye paketi seçili 5393 hükümleriyle sınırlıdır. Kaynak & üretim bölümünde kullanılan kesitleri, içerik masasında soru başına madde/bent dayanağını inceleyebilirsin. Çoktan seçmeli ve Karar Pusulası soruları beş seçeneklidir. Sayısal meclis örneklerinde ilk toplantı, ertelenen toplantı ve karar yeter sayısı ayrımına dikkat et. Tümü taslaktır; mobil yayın yapılmaz. [Ayrıntılı kaynak ve kapsam kaydı](administration-content-review.md).

## Anayasa / Paket 01

- 120 yeni taslak etkinlik; altı mod için 20'şer. Eski 25 pilot kaydından ayrı.
- Resmî kaynak: https://www.anayasa.gov.tr/tr/mevzuat/anayasa/
- 9 Ekim 2026'da HTML metnindeki 1–11. maddeler doğrudan okunmuştur. Ağ kısıtı nedeniyle ilk erişim başarısız, izinli salt okunur istekte başarılı olmuştur.
- Metin kopyasında başlık ve tarihsel dipnotlar çıkarılmış; yürürlükte gösterilen madde metinleri korunmuştur. İkinci resmî kaynak karşılaştırması ve kullanıcı içerik incelemesi bekler.
- İçerikler öğretim taslaklarıdır; ölçülmüş sınav zorluğu veya yayıma hazır hukuki doğruluk garantisi yoktur. Basit boşluk/kart içerikleri sırf seviye kotası için ileri etiketlenmemiştir.
- Aynı kazanımın farklı yöntemlerle pekiştirilmesi kasıtlıdır. 120 kayıt, 120 farklı hukuki hüküm anlamına gelmez. Anlamsal tekrar ve çeldirici kalitesi editör incelemesinin parçasıdır.
- Kontroller yapı, tekil kimlik/metin, seçenekler, mod dağılımı, kaynak alanları, taslak durumu, yedek ve tekrar açmanın veri koruması üzerinedir; hukuk uzmanı incelemesinin yerine geçmez.
- Paketi açmak veya soruyu onaylamak mobil yayın yapmaz. Sonradan eklenen **Mobil aktarım** ekranında seçmek, JSON indirmek ve mobilde açıkça yüklemek gerekir; bulut / Store dağıtımı henüz yoktur.

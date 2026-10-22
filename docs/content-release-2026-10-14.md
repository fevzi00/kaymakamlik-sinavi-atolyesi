# Açık kullanıcı kararıyla toplu onay ve mobil yayın

14 Ekim 2026. Kullanıcı: “ben gerekli incelemeleri yaptım ve tüm soruların onaylanıp yayına alınmasına karar verdim.” Bu karar mevcut aktif içeriklere uygulandı; önceki üretim kapanışı değişmedi, yeni soru üretilmedi.

## İşlem ve korunan veriler

- Revizyon816:3321 aktif,1131 onaylı,2190 taslak;53 arşiv kayıt.
- Ön kontrol: bütün aktif içerikler teknik mobil yayın kontrolünü geçti. Önerilen paket5448369 bayt;8 MB sınırının altında.
- Revizyon817:2190 taslak kullanıcı kararına dayanarak onaylandı. İçerik kimlikleri, metinler, cevaplar, seçenekler, kaynaklar, tarihler, eski notlar, konu ağacı ve seçili alan korundu. Arşivler ve alternatif dil revizyonları dışarıda kaldı.
- Onay zamanı:2026-10-14T11:23:20.363Z (Türkiye saati14:23). Kullanıcı adına tek tek kaynak/cevap/dil kontrol kutuları uydurulmadı. Mevcut geçerli kontrol kayıtları korundu; yeni onaylarda kutular boş, karar zamanı ve içerik anlık görüntüsü kaydedildi.
- Revizyon818: aynı yayıncı kimliğiyle mobil **v3** oluşturuldu ve uygulamanın içerik varlığı güncellendi.3321 aktif içerik onaylı; taslak0. Arşiv53.
- İki kayıt işlemi de mevcut ortak servis üzerinden beklenen revizyonla yapıldı; `.local/admin-library/library.json` doğrudan yazılmadı. Eşzamanlı değişiklikte sessiz üzerine yazma yok.

Toplu onay uygulaması yalnız açık karar alan `apps/admin/src/bulkApproval.ts` ve `scripts/approve-all-active.mjs` üzerinden yapılır. Script varsayılan olarak salt okunur ön kontroldür; yazmak için açık `--apply` gerekir. Otomatik panel açılışına bağlanmadı. Teknik engel varsa bütün işlem durur; kontrol tarihleri/seçenekler uydurularak engel aşılmaz.

## v3 paket

- Kimlik:`kaymakam-752fe5ca-a5b0-4fc4-8672-edaec3e95873`.
- Uygulama varlığı:`apps/kaymakam_app/assets/content/approved-kaymakam.json`.
- Yayın arşivi:`.local/releases/kaymakam-752fe5ca-a5b0-4fc4-8672-edaec3e95873-v3.json`.
- Yayın öncesi onaylı bankanın yedeği:`.local/releases/library-before-v3-817.json`.
- Toplu onay öncesi ortak bankanın geri alınabilir kopyası:`.local/admin-library/backups/previous-ada1846eb33e2c955450118a04aa129791c099f0e3b2effe9a7bc3efac3aa037.json`.
- Gövde SHA-256:`bf02e03514df9e54c6d54f28e679cca0ddd932d91012435e261ce19e68bc51c0`.
- Dosya SHA-256:`fa0cf788ca0b9e3f29113cc36a4729231780fd534f68ec9f98b85a721f8bb300`.
- Eski v2 dosyası saklandı; eski1129 mobil kimliğin tamamı v3 içinde mevcut. Toplam mobil havuz2192 etkinlik büyüdü; bu tur yeni üretim yapılmadı, mevcut içerik yayımlandı.

| Mod | Yayımlanan etkinlik |
| --- | ---: |
| Klasik çoktan seçmeli | 1034 |
| Doğru / yanlış | 457 |
| Seçenekli boşluk | 456 |
| Bilgi kartları | 456 |
| Önce Hatırla | 457 |
| Karar Pusulası | 461 |
| **Toplam** | **3321** |

Bilgi Akışı aynı456 bilgi kartını kullanır; ikinci bir içerik üretimi veya soru sayısı değildir.

| Ders | Mobilde |
| --- | ---: |
| Anayasa Hukuku | 574 |
| İdare Hukuku | 613 |
| Türkiye’nin İdari Yapısı | 222 |
| Türkiye’de Mahalli İdareler | 318 |
| Ekonomi | 575 |
| Atatürk İlkeleri ve İnkılap Tarihi | 402 |
| Türkiye’nin Sosyo-Ekonomik Yapısı | 301 |
| Demokratikleşme ve İnsan Hakları | 316 |

## Doğrulama

- Admin tam test seti249/249 geçti; TypeScript/Vite derlemesi başarılı. Büyük paket parçası performans uyarısı sürüyor.
- Flutter: `bundled_content_test.dart`, `mobile_publication_test.dart`, `knowledge_flow_test.dart` toplam22/22 geçti.
- Flutter testi v3’ün3321 içeriğini ve456 kartını yükledi; tekrar yüklemenin mükerrer kayıt oluşturmadığını, kayıtlı soru/kartların ve başka paketlerin korunmasını, daha yeni elle yüklenmiş sürümün geriye düşürülmemesini ve bozuk paketin reddini doğruladı.
- Yayın dosyası arşivdeki v3 ile aynı; bütünlük özeti geçerli ve v2 kimlikleri korunuyor.
- Yayınlanmış havuzda8 ders ×3 seviyenin her birinde altı mod için içerik var; boşluklarda seçenekler mevcut. Bu ders/seviye düzeyinde çalışabilirlik kontrolüdür, her ayrıntılı alt kazanımın tam kapsam garantisi değildir.
- Android/iOS Store yüklemesi, yeni APK/AAB veya gerçek cihaz kabulü bu işlemde yapılmadı.

## Uygulamada görme ve sıradaki aşama

Çalışan Flutter oturumunu kapatıp yeniden `flutter run` çalıştır. Yeni derlemenin başlangıcında v3 paket otomatik kurulur; mevcut kullanıcı ilerlemesi silinmez. Uygulamada aynı yayıncıya ait v3’ten daha yeni bir paket varsa güvenlik kuralı gereği geriye düşürülmez.

Admin panelde kontrol bekleyen liste boş görünmesi bu kez kayıt kaybı değil, tamamının onaylı olmasıdır. Durumu “Tümü” veya “Yayına hazır” seçerek içerikleri gör. Yerel servis:http://localhost:5173/.

Sıradaki çalışma artık içerik üretimi değil, mağaza hazırlığıdır: gerçek uygulama kimliği ve imza, gizlilik/kullanım hakları, ödeme/abonelik kararı, iOS/gerçek cihaz doğrulaması ve mevcut deneme taslaklarının alt konu dağılımını ürün kapsamına göre kesinleştirme. Şu anki kaynak denetiminde Android örnek `com.example` kimliği ve debug imzalı release yapılandırması hâlâ mevcut. Kullanıcının içerik onayı bu teknik mağaza adımlarının tamamlandığı anlamına gelmez.

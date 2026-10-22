# 0.1.7+8 — ödeme güvenliği ve mağaza hazırlığı

18 Ekim 2026. Kullanıcının belirlediği destek `fevziucak.dev@gmail.com`, yayıncı `Serena Ed-Tech`. Alan adı yok. Tablet kontrolleri kapalı teste, Premium ekranının yeni tasarımı sonraki çalışmaya bırakıldı. Bu çalışmada Premium yerleşimi yeniden tasarlanmadı; test/canlı metinleri ve erişim açıklaması güncellendi. Yeni içerik üretilmedi, onaylı banka değişmedi.

## Tamamlanan kod ve belgeler

- Tek seferlik gerçek satın alım için ayrı, varsayılanı kapalı canlı mod; istemci/sunucu test-canlı uyumu kontrolü.
- Google doğrulaması → kalıcı erişim kaydı → acknowledgment → yeniden Google kontrolü sırası korundu.
- Kalıcı iade özeti, geç/tekrarlı bildirimle erişimin tekrar açılamaması, sunucu yetki sınırları ve işlev testleri.
- Google imzalı, audience/issuer/e-posta doğrulamalı RTDN alıcısı ve sayfalı Voided Purchases tarayıcısı.
- Android Keystore AES-GCM ile cihaz açılışına bağlı en fazla 24 saatlik çevrimdışı kayıt. Ham satın alma belirteci saklanmaz. Boş geri yükleme veya kesin ret erişimi temizler; geçici ağ hatası süreli geçerli hakkı tek başına silmez.
- Uygulamada çevrimdışı gizlilik politikası ve kopyalanabilir destek adresi. Aynı politikadan herkese açık web yayımı için HTML export aracı.
- Mağaza açıklamaları, veri güvenliği hazırlık rehberi ve dış kurulum kılavuzu.
- Canlı paket seçeneği için HTTPS politika ve sunucu hazırlık kontrolleri; varsayılan derleme hâlâ yalnız lisans testi.

## Gerçekten uygulanan uzak değişiklik

Yalnız `hblatgplacvdaaokxiwr` projesine ek iade şeması ve `verify-play-purchase`, `play-notifications`, `play-reconcile` dağıtıldı. Eski satın alma kayıtları ve kurulum parmak izleri korundu. Satış bayrakları değiştirilmedi. Kontrol:

- `verify-play-purchase` GET → 200, `mode:test`, `acceptsRealPurchases:false`.
- Boş satın alma isteği → reddedildi.
- `play-notifications` → 503; beklenen push servis hesabı henüz tanımlanmadı.
- Yetkisiz `play-reconcile` POST → 401.
- Bu çalışmada Pub/Sub aboneliği, cron işi, yeni secret veya gerçek satın alım oluşturulmadı; mevcut bir siparişe iade verilmedi.

## Doğrulama

- Flutter analyze: temiz.
- Flutter test: **142/142**.
- Node ödeme testleri: **25/25**.
- PGlite SQL entegrasyon testleri: **16/16**.
- Üç Edge Function için Deno type check: temiz.
- İmzalı release AAB derlemesi: başarılı, 59.0 MB. Jarsigner ve önceki upload sertifikası eşleşmesi doğrulandı.
- Paket kimliği, versionCode 8 / versionName 0.1.7, HTTPS ve Billing izinleri, paket içindeki onaylı içerik özeti doğrulandı.
- Android Keystore davranışının gerçek cihaz testi ve Google'dan gerçek RTDN teslimi henüz yapılmadı; birim test ve başarılı native derleme bunların yerine geçmez.

## Yeni test paketi

`apps/kaymakam_app/build/app/outputs/bundle/release/app-release.aab`

SHA256: `96FF6B25A8B49C45A083358DB795FB33424D76F2839AA67A2BC8726C06900820`

Önceki AAB `.local/play-test-builds/` altında SHA256 adlı kopyayla korundu. Yeni paket Play Console'a yüklenmedi. **Bu test AAB'si üretime terfi ettirilmemeli; gerçek ödeme açan final aday değildir.**

Onaylı içerik SHA256 (değişmedi): `FA0CF788CA0B9E3F29113CC36A4729231780FD534F68EC9F98B85A721F8BB300`.

## Kalan yayın kapıları

1. `docs/play-data-safety.md` yönergesiyle `.local/store/privacy/index.html` dosyasını herkese açık HTTPS adresinde yayımlama. Domain satın almak şart değil. Politika URL'si şu an yok.
2. `docs/play-live-activation.md` içindeki authenticated Pub/Sub, secret/Vault, saatlik kontrol ve işletim alarmı kurulumu. Cron SQL hazır, çalıştırılmadı.
3. Yeni pakette lisans satın alma, yeniden açılış/çevrimdışı kayıt, iade ve tekrar geri yükleme cihaz testleri.
4. `docs/play-store-listing.md` metinleriyle Play Console alanları; altyapı log ayarları doğrulandıktan sonra veri güvenliği beyanı. Mağaza görselleri, simge ve hedef kitle/derecelendirme formunun güncel Console durumu bu çalışmada doğrulanmadı.
5. Kapalı test ve tablet kontrolleri; şartlar sağlandıktan sonra üretim erişimi/yayın başvurusu. Başvuru kabulü teknik testlerden ayrı bir mağaza kararıdır.
6. Yukarıdakiler tamamlanınca yeni versionCode ile canlı aday, lisans testi ve kontrollü gerçek satışa geçiş.

Bu nedenle ödeme/store hazırlığında kod ve belge ilerlemesi tamamlandı; **uygulamanın mağazada yayını veya bütün dış kurulumların tamamlanması iddia edilmiyor**.

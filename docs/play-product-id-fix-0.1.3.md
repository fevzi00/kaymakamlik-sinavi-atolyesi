# Play ürün kimliği düzeltmesi — 0.1.3+4

> Kullanıcı yeniden açılış/geri yüklemenin doğrulama gösterdiğini de bildirdi.
> Sonraki aşama 30 soruluk demo ve Tam Erişim kapılarıdır:
> [demo-access-0.1.4.md](demo-access-0.1.4.md). Eski testler burada tarihsel kayıttır.

## İlk cihaz satın alma sonucu

Kullanıcı yeni sürümle satın alımın onaylandığını ve Google Play satın alımı
doğrulama bildirimi gördüğünü bildirdi. Ardından salt okunur toplu sorgu:
`receipt_count=1`, `active_current_product_test_receipts=1`, `real_receipts=0`.
Token, işlem kimliği veya kişisel bilgi okunmadı. Yalnız test makbuzu kaydı var;
gerçek para makbuzu kaydı yok. Önceki "cihazda satın alma görülmedi" notları
bu ilk denemeden önceki durumdur. Makbuz tablosu tek başına acknowledgement
durumunu kanıtlamaz; uygulamanın doğrulama sonucunu kullanıcı bildirdi.

Sıradaki cihaz kabulü: uygulamayı tamamen kapat/aç, doğrulama işaretini kontrol
et ve aynı Google Play hesabıyla Satın alımları geri yükle düğmesini dene.
Tekrar satın alma başlatma, uygulamayı silme. Geri yükleme, iade/iptal, bekleyen
ödeme ve ağ kesintisi kabulü henüz tamamlandı sayılmaz. Üretim satışı, demo
sınırları ve kapalı test şartlarının tamamlandığı sonucu çıkarılmaz.

## Ekran görüntüsüyle doğrulanan nedenler

Kullanıcının Play Console görüntüsünde gerçek, değiştirilemeyen ürün kimliği
**`ksatolye_full_access`**, satın alma seçeneği **`standard`**, ülke **Türkiye**
ve seçenek durumu **Taslak** görünüyor. Önceki uygulama ve doğrulama işlevi
`kaymakam_full_access` bekliyordu. Görünen ürün adı Tam Erişim doğru olsa bile
ürün kimliği eşleşmesi gerekir. Ürünü silme veya yeni ürün oluşturma yapılmadı.

## Düzeltmeler

- Mobil mağaza sorgusu/checkout/geri yükleme ve sunucu handler'ı artık yalnız
  `ksatolye_full_access` kullanır. Paket adı `com.serenaedtech.kaymakam` korunur.
- Sürüm **0.1.3**, kod **4**. Hesap/giriş yok; tek seferlik satın alma modeli
  değişmedi. Mağaza fiyatı uygulamada uydurulmaz.
- Katalog hatası/boş liste açıklaması ayrı tutulur. Başlangıçtaki otomatik boş
  geri yükleme artık bu açıklamayı veya yeniden yükleme düğmesini gizlemez.
- Mevcut uygulanmış migration dosyaları/parmak izleri değiştirilmedi.
  `20261017210000_play_store_product_id.sql` ek migration olarak çalışır.
  Eski ürünün makbuz satırları varsa aynen korunur; aynı tokenın yeni ürüne
  aktarılması RPC tarafından reddedilir. HTTP uç noktası eski ürünü kabul etmez.
- Yeniden çalıştırılabilir kurulum eski `play-accountless-v1` kaydını korur;
  yeni `play-product-id-v2` kaydı ekler. Upgrade fingerprint:
  `ec9d4a14d70c5b14b9568b64d4d0ca3a086be27146acec47c1f46ef9295f5dad`.

Yalnız hedef Supabase projesinde kurulum ve işlev dağıtımı başarılı. GET kontrolü
200, test modu, `acceptsRealPurchases=false`, ürün `ksatolye_full_access` döndürdü.
Eski kimlikli POST 400 ile Google'a gitmeden reddedildi. Makbuz sayısı 0 olarak
salt okunur doğrulandı. Gerçek mağaza satın alımı yapılmadı, secret değerleri
okunmadı. Test sunucusu açık kalıyor; gerçek para makbuzları hâlâ reddediliyor.

Doğrulama: **125 Flutter**, **21 Node**, **15 SQL** testi başarılı; Flutter
statik analizi ve Deno tip kontrolü temiz. SQL testleri eski kayıtların korunması,
aynı tokenın ürünler arasında taşınamaması ve tekrar kurulum senaryosunu içerir.
İçerik bankasına dokunulmadı; soru üretimi kapalıdır.

İmzalı AAB başarıyla üretildi: `apps/kaymakam_app/build/app/outputs/bundle/release/app-release.aab`.
Sürüm **0.1.3+4**, SHA-256:
`96C7B3529368753BFECF3FB2401040C24DF7805911ED76DF2C94C08ECA19CD20`.
Mevcut upload sertifikası, paket kimliği, sürüm/izinler ve paket içindeki
onaylı içerik hash'i doğrulandı. Önceki AAB korunuyor. Jarsigner exit 0;
önceki paketteki JDK sertifika/zaman damgası/JarInputStream uyarıları sürüyor.
Google Play yüklemesi veya ürün etkinleştirme yapılmadı.

## Kullanıcının yapacağı işler

1. Görüntüde `standard` satırının sağındaki **Etkinleştir** düğmesine basıp
   işlemi tamamla. Seçenek artık Taslak kalmamalı; Türkiye fiyatını kontrol et.
   Bu işlem uygulamayı üretim kanalına yayınlamak değildir. Ürünü silme.
2. Yeni AAB'yi mevcut test kanalına yükle: **0.1.3**, kod **4**. Eski 0.1.2
   dosyasını yeniden yüklemek kimlik uyuşmazlığını çözmez. Telefonu Play'den
   güncelle, silip kurma veya uygulama verilerini temizleme.
3. Uygulamayı tamamen kapatıp aç → Tam Erişim → ürün/fiyat → Test satın alımını
   başlat. Yalnız Google'ın lisans **test kartı** ile devam et; gerçek kart veya
   başka gerçek ödeme yöntemi görünürse iptal et.

Uygulama, ürünü etkinleştirdiğimizi veya Play Console yüklemesi yaptığımızı
iddia etmez. Bunlar kullanıcı tarafından yapılacak adımlardır. Mağaza yayılımı
ve gerçek cihaz sorgusu ayrıca doğrulanacak. Satın alma/ack/geri yükleme/iade
başarısı henüz cihazda görülmedi. Önceki test adımları için
[play-license-test-0.1.2.md](play-license-test-0.1.2.md) belgesi geçerlidir; ürün
kimliği ve sürüm konusunda bu belge önceliklidir.

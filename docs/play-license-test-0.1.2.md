# Google Play lisans testi — 0.1.2+3

> Sonraki düzeltme: Play Console görüntüsü gerçek kimliğin
> `ksatolye_full_access`, seçeneğin ise Taslak olduğunu doğruladı. Önceki
> `kaymakam_full_access` varsayımı ve 0.1.2 paketi bu ürünle uyumlu değildir.
> Güncel kod/sunucu ve 0.1.3+4 adımları:
> [play-product-id-fix-0.1.3.md](play-product-id-fix-0.1.3.md).

Bu paket **test içindir**, üretim yayını veya canlı satışa hazır sürüm değildir.
Uygulama hesabı yoktur. İçerik üretimi yapılmadı; 3.321 yayınlı kayıt korunur.
Kullanıcı lisans testi hazırlığını ve Play üzerinden güncellemeyi tamamladığını
bildirdi. Bunun ardından sunucu **yalnız test makbuzlarını** kabul edecek şekilde
açıldı. Gerçek ödeme makbuzları kod düzeyinde hâlâ reddedilir. Telefondaki ödeme
ekranının lisans test kartını gösterdiği ve gerçek satın alma/geri yükleme sonucu
henüz cihazda doğrulanmadı.

## Güncel sunucu testi durumu

Yalnız `hblatgplacvdaaokxiwr` projesinde
`PLAY_TEST_VERIFICATION_ENABLED=true` ayarlandı. Başka secret değeri okunmadı
ve değiştirilmedi. Function kodu, veritabanı şeması, içerik veya kullanıcı kaydı
bu etkinleştirme sırasında değiştirilmedi. Uzak kontrol:

- GET → HTTP **200**: `status=ready`, `mode=test`,
  `acceptsRealPurchases=false`, doğru paket ve ürün.
- POST `{}` → HTTP **400**: `invalid_request`; makbuzsuz erişim verilmiyor.
- Bu kontroller hesap veya satın alma oluşturmaz; Google OAuth/gerçek mağaza
  makbuzu doğrulaması, acknowledgement ve geri yükleme cihaz testiyle sınanacak.

Testi durdurmak gerekirse aynı projede
`PLAY_TEST_VERIFICATION_ENABLED=false` ayarlanır. Mobil ön kontrol yeni checkout
ve geri yükleme doğrulamalarını engeller. Bu anahtar daha önce Play'de başlamış
bir işlemi iptal veya iade etmez; varsa o işlem ayrıca ele alınmalıdır.

## Hazırlanan paket

İmzalı `app-release.aab` başarıyla derlendi ve yerel kimlik/sürüm, internet ve
faturalandırma izinleri, içerik hash'i ve sertifika kontrolleri geçti.
SHA-256: `B65ACA3C4FD9D6AC9C964023CAC288316EB1DD543B6CD63DD9821A3E04D79329`.
Upload sertifikası önceki paketle aynı:
`35:6C:D6:38:14:05:80:19:5D:C1:57:24:91:84:74:2F:5D:F7:1A:12:28:2D:B8:8A:E0:D9:CE:01:4C:85:4E:E2`.
İçerik hash'i önceki sürümle aynı:
`FA0CF788CA0B9E3F29113CC36A4729231780FD534F68EC9F98B85A721F8BB300`.

JDK 25 `jarsigner -verify` çıkış kodu 0 / `jar verified` verdi. Önceki Play'e
yüklenen pakette de görülen kendinden imzalı sertifika/zincir, zaman damgası ve
JarFile/JarInputStream sıralama uyarıları mevcut; imza kontrolü başarısız olmadı.
Bu, Play yükleme/işleme onayı değildir. Önceki AAB `.local/play-test-builds/`
altında eski hash'iyle korunuyor. İmza anahtarı veya şifre değiştirilmedi.

## Kullanıcının Play Console'da yapacakları

### Cihazdan bildirilen ilk sorun

Kullanıcı 0.1.2 güncellemesinden sonra satın alma düğmesini göremediğini, geri
yüklemenin yalnız "Google Play hesabında etkin satın alma bulunamadı" dediğini
bildirdi. Sunucu GET kontrolü hâlâ 200/test-only; bu sonuç Google Play ürününün
telefon hesabına sunulduğunu kanıtlamaz. Ürün kimliği/etkinlik/ülke ve gerçek
mağaza sorgusu sonucu henüz bağımsız doğrulanmadı; "ürün kesinlikle pasif" denmez.

Kodda bağımsız bir arayüz hatası doğrulandı: başlangıçtaki ürün yükleme
hatası/boş liste mesajını sonraki boş geri yükleme ezebiliyor, phase ready
olunca yeniden yükleme düğmesi de gizleniyordu. Özellikle uygulama sunucu testi
açılmadan önce başlatılmışsa eski boş katalog durumu ekranda kalabilir. 0.1.2'de
önce uygulamayı son uygulamalar listesinden tamamen kapatıp yeniden açmak,
ardından Tam Erişim'e girmek ürün sorgusunu yeniden başlatır. Veri temizleme,
yeniden kurulum veya yeni ürün oluşturma ilk çözüm değildir.

Kaynakta katalog açıklaması ayrı tutuldu; boş geri yükleme bunu temizlemez.
Boş/hatalı katalogda yeniden yükleme düğmesi korunur, mağaza bağlantı ve sorgu
hataları ayrılır. Statik analiz temiz ve 25 satın alma testi başarılı, iki yeni
regresyon testi dahil. **Bu düzeltme henüz yeni AAB'ye derlenmedi; telefondaki
0.1.2 paketinde yoktur.** Play ürün durumunun ekran görüntüsüyle netleşmesi,
gereksiz bir mağaza güncellemesinden önce mevcut sürümle denenecek adımdır.

1. Geliştirici hesabının ana ekranında **Ayarlar → Lisans testi** bölümünü aç.
   Telefondaki **Google Play satın alma hesabını** içeren e-posta listesini seç
   veya oluştur; lisans test kullanıcıları olarak kaydet. Uygulamaya kayıt/giriş
   eklenmez; buradaki hesap telefonun Google Play hesabıdır. Geliştiricinin kendi
   yayın hesabı da Google'a göre lisans test kullanıcısıdır. Yine de ödeme
   ekranındaki hesabı ve test kartını kontrol et.
2. Kaymakam uygulamasının **Tek seferlik ürünler** bölümünde
   `kaymakam_full_access` / Tam Erişim ürününü kontrol et. Satın alma türü
   non-consumable kalıcı satın alma, seçenek `standard`, Türkiye 499 TL.
   Lisans testi için ürünün ve satın alma seçeneğinin kullanılabilir/yayınlanmış
   olması gerekir; taslak ürün listelenmeyebilir. Ürünü etkinleştirmeden önce
   lisans test hesabını hazırla. Üretim sürümü yayınlaman gerekmez.
3. Zaten kullandığın **dahili veya kapalı test kanalında** yeni sürüm oluştur.
   `apps/kaymakam_app/build/app/outputs/bundle/release/app-release.aab` dosyasını
   yükle. Play sürüm bilgisinde **0.1.2**, kod **3**, paket
   **com.serenaedtech.kaymakam** görünmeli. Otomatik mağaza yüklemesi yapılmadı.
   Mevcut kapalı test katılımcılarını çıkarma veya sırf ödeme için dahili teste
   taşıma; kapalı test şartı ayrı ilerler. Satın alma testini aynı kanalda yapabilirsin.
4. Telefonundaki mevcut uygulamayı **Play üzerinden güncelle**, silip kurma.
   Uygulama menüsü → Uygulama hakkında bölümünden sürümü doğrula.
5. Kullanıcı bu hazırlıkları tamamladığını bildirdi; test sunucusu açıldı.
   Aşağıdaki kısa cihaz testine geçilebilir. Telefonu yeniden başlatmak veya
   uygulamayı tekrar kurmak gerekmez; uygulamayı kapatıp açmak yeterlidir.

**Önemli:** Kapalı/dahili test kullanıcısı olmak tek başına ücretsiz ödeme
anlamına gelmez. Google Play ekranında **Test card, always approves / her zaman
onaylayan test kartı** gibi bir test yöntemi olmalı. Gerçek kart, operatör ödemesi
veya başka gerçek ödeme yöntemi görünürse **iptal et**. Sunucunun gerçek makbuzu
reddetmesi, Google'ın öncesinde tahsilat yapamayacağı anlamına gelmez. Bu nedenle
lisans testi hazırlığı ve ödeme yöntemi kontrolü zorunludur. Uygulama kendi başına
hangi Play hesabının lisans test kullanıcısı olduğunu tespit edemez.

## Sunucu testi açıldıktan sonra kısa cihaz testi

- İnternet açıkken üstteki rozet → **Tam Erişim**. Mağaza ürünü/fiyatı görünmeli.
  Kullanıcı kaydı, şifre veya uygulama hesabı istenmemeli.
- **Test satın alımını başlat** → uyarıyı oku → Google'ın test kartıyla onayla.
  Sonuç **Test satın alımın doğrulandı** olmalı. Aynı ürün ikinci kez alınamamalı.
- Uygulamayı tamamen kapatıp aç; sonra **Satın alımları geri yükle** düğmesini
  dene. Aynı Play hesabının test satın alımı yeniden doğrulanmalı.
- İptal denemesinde doğrulandı yazmamalı. Ret/bekleme senaryolarında varsa
  uygun Google test kartlarını kullan; bekleyen ödeme başarı sayılmamalı.
- İnternet kesikken doğrulama başarılı sayılmamalı; mevcut çalışma içeriği ve
  yerel kayıtlar etkilenmemeli. İnterneti açınca geri yüklemeyi tekrar dene.
- İade testi için Play Console'da yalnız kendi **test siparişini** seçip iade
  ve geri alma uygula; ardından uygulamada geri yükle. Test doğrulama işareti
  kalmamalı. Bu sürümde tüm çalışma içeriği test amacıyla açık kaldığından
  doğrulama işaretini kontrol et; içerik kilidi henüz etkin değil.
- Yeniden kurulum testi öncesi Verilerim ve yedekleme ile dosya yedeği al.
  Kaldırma yerel geçmişi silebilir. Aynı Google Play hesabıyla satın alım geri
  gelir; çalışma geçmişi ayrıca kendi yedeğinden yüklenir. İlk test için silme
  gerekmez; geçmişini riske atma.

Sorun olursa yalnız ekran görüntüsü, uygulama sürümü ve adımı paylaş. Satın alma
tokenı, Google servis hesabı JSON'u, şifre veya kart bilgisi gönderme.

## Geliştirme ve güvenlik notu

`scripts/build-play-license-test.ps1` public yapılandırmayı izinli iki alanla
sınırlar; pub get → analiz → tüm Flutter testleri → imzalı AAB akışını yürütür.
Derleme `PLAY_BILLING_TEST_MODE=true` içerir; genel derlemelerin varsayılanı hâlâ
kapalıdır. Paket adı, sürüm, internet/BILLING izinleri, HTTPS zorunluluğu, upload
sertifikası ve paket içindeki onaylı içerik hash'i kontrol edilir. Önceki AAB
silinmeden `.local/play-test-builds/previous-<SHA256>.aab` olarak korunur.
Ürün etkinleştirme, mağazaya yükleme veya sunucu secret değişimi yapmaz.

Mobil satın alma/geri yükleme öncesi GET hazırlık sorgusu yapılır: doğru paket,
ürün, `mode=test`, `acceptsRealPurchases=false` ve `status=ready` şarttır. Kontrol
önbelleğe alınmaz; sunucu testi geri kapatılırsa yeni checkout engellenir.
İstek yalnız public apikey taşır, uygulama hesabı veya makbuz istemez. Sunucu
kapalı veya erişilemiyorsa neden kullanıcıya gösterilir. Bu bir kullanıcıya göre
lisans testi yetkilendirmesi veya canlı ödeme güvenlik sistemi değildir.

Sunucu `verify-play-purchase` sürüm 3 olarak dağıtıldı. İlk dağıtım sırasında GET
ve POST `{}` HTTP 503 `purchase_verification_disabled` verdi; kullanıcı kurulumu
tamamladıktan sonraki etkin durum bu belgenin başında kayıtlıdır. Sunucu secret
değerleri okunmadı; yeni kullanıcı veya ödeme oluşturulmadı. Uçtan uca Google
satın alımı bu kontrollerle yapılmış sayılmaz.

Kod doğrulaması: **123 Flutter testi** ve **21 Node testi** başarılı, Flutter
statik analizi temiz, Deno tip kontrolü başarılı. SQL değişikliği yapılmadı;
önceki 14 SQL testi bu turdaki değişikliklerin dışındadır.

Ücretsiz demo sınırları, canlı hak/offline politikası, iade/tekrar deneme takibi,
mağaza gizlilik/veri beyanları ve kapalı test/üretim onayı ayrı kalan işlerdir.

Resmî rehberler (17 Ekim 2026 kontrol edildi):
- https://support.google.com/googleplay/android-developer/answer/6062777?hl=tr
- https://developer.android.com/google/play/billing/test

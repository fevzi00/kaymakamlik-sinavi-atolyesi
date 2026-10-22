# Hesapsız satın alma kararı — 17 Ekim 2026

> Güncel mağaza kimliği: `ksatolye_full_access`. Kullanıcının ekran görüntüsünde
> doğrulandı; eski ürün varsayımını kullanan notlar tarihsel kayıttır.
> [0.1.3+4 düzeltmesi](play-product-id-fix-0.1.3.md).

Bu belge önceki hesap/giriş gereksinimlerinin yerini alır. Kullanıcı uygulamada
hesap oluşturma veya giriş/çıkış istemiyor. Gizli anonim Supabase Auth hesabı da
oluşturulmaz. Yerel çalışma kimliği değiştirilmez. Soru üretimi kapalıdır.

Sonraki lisans testi paketi ve cihaz adımları:
[play-license-test-0.1.2.md](play-license-test-0.1.2.md). Bu belgedeki sürüm 2 ve
0.1.1+2 durum notları önceki hesapsız geçişin doğrulama kaydıdır; yeni işlev sürüm
3'e güncellendi. Kullanıcının lisans hazırlığı ve güncellemeyi tamamladığını
bildirmesinden sonra test sunucusu açıldı; GET 200 test-only ve makbuzsuz POST
400 doğrulandı. Gerçek para makbuzları reddedilmeye devam ediyor. Aşağıdaki
"henüz açılmadı" ifadeleri ilk hesapsız geçişin tarihsel durumudur.

## Kullanıcı akışı

- Uygulama doğrudan açılır; e-posta, şifre veya doğrulama kodu istenmez.
- Tek seferlik **Tam Erişim**, hedef Türkiye fiyatı **499 TL**. Abonelik yoktur.
  Gerçek fiyat mağazadan okunur. Ödeme Google Play satın alma ekranında yapılır.
- Yeniden kurulum veya başka Android cihazda aynı Google Play hesabının sahip
  olduğu satın alımlar sorgulanır; makbuz sunucuda tekrar doğrulanır. Geri yükleme
  düğmesi vardır. Ek uygulama hesabı gerekmez; farklı Play hesabına aktarma yoktur.
- Çalışma geçmişi/işaretler/puanlar cihazda kalır. Satın alma geri yükleme bu
  verileri geri getirmez. Mevcut dışa/içe aktarma yedeği kullanılabilir.
- Android satın alımı için iOS erişimi sözü verilmez; iOS bu aşamanın dışında.

## Uygulanan teknik değişiklikler

Mobil Auth bağımlılığı, giriş/hesap ekranları ve auth callback intent filter
kaldırıldı. `MembershipRuntime` tek uygulama ömürlü Play dinleyicisini yönetir;
açılış/resume sırasında ürünler ve sahip olunan satın alımlar uzlaştırılır.
Play Billing'e uygulama kullanıcı kimliği gönderilmez. HTTP doğrulayıcı yalnız
ürün ve mağazanın verdiği gizli tokenı TLS ile sunucuya yollar; Authorization
kullanıcı JWT'si, e-posta veya yerel çalışma kimliği göndermez. Yanıtın token
hash'i istekle eşleşmeden başarılı kabul edilmez. Token log/yedek/tercihlere yazılmaz.

Sunucu Google Developer API üzerinden sabit paket/ürün, satın alma durumu,
iade/tüketim/test/ack durumunu doğrular. Kalıcı kayıt → ack → Google'dan tekrar
kontrol → başarı sırası korunur. Ham token saklanmaz; tokenın SHA-256 özeti işlem
anahtarıdır. Tekrar/geri yükleme aynı işlem UUID'sini döndürür. Genel dakika
limiti 300; token başına 10. İstemciler makbuz tablolarını okuyamaz/yazamaz veya
sunucu RPC'lerini çağıramaz. Bu yaklaşım tokenın gizli tutulmasına dayanır;
çalınan bir token sahibini ayrıca uygulama hesabıyla ayırt etmez. Değiştirilmiş
istemcilere karşı kusursuz kopyalama koruması iddiası yoktur.

`20261017200000_accountless_play_receipts.sql` ve tekrar çalıştırılabilir kurulum
betiği yalnız yeni `play_receipts`, `play_receipt_rate`, `record_play_receipt`,
`take_play_receipt_slot` nesnelerini kullanır. Eski hesap bağlı tablolar ve
`play-v1` kurulum kaydı korunur; yeni uç nokta bunları kullanmaz.

## Uzak kurulum ve doğrulama

Yalnız `hblatgplacvdaaokxiwr` projesine yeni şema ve `verify-play-purchase`
işlevi dağıtıldı. İşlev ACTIVE, sürüm 2, `verify_jwt=false`. Yeni kurulum anahtarı
`play-accountless-v1`, kaynak fingerprint:
`d1be02f7c495dd7c2c2c4117882b78dc4a94162a2eeebdb2eebd60857aea7e94`.

Salt okunur uzak kontrol: iki tabloda RLS açık; istemcinin makbuz okuma, hak
yazma ve sunucu RPC çağrısı izinleri kapalı; yeni satın alma kaydı 0; hem eski
hem yeni kurulum kaydı duruyor. POST `{}` → HTTP 503
`purchase_verification_disabled`. Secret değerleri okunmadı. Hesap veya ödeme
oluşturulmadı. İçerik kütüphanesi ve imza anahtarı değiştirilmedi.

## Açık sınırlar ve sonraki doğrulama

Gerçek ödeme **kapalıdır**. Sunucu kodu yalnız test makbuzlarını kabul edecek
şekildedir; `PLAY_TEST_VERIFICATION_ENABLED` henüz açılmadı. Mobil varsayılan
derleme de kapalıdır. Test sürümü için public yapılandırma ile
`--dart-define=PLAY_BILLING_TEST_MODE=true` gerekir. Kapalı test listesi ve lisans
test kullanıcıları farklı ayarlardır; test kartı yoksa ödeme iptal edilmelidir.
Bu belgede gerçek Google OAuth/Play izinlerinin veya satın alma tokenının cihazda
uçtan uca denendiği iddia edilmez.

Canlıya geçmeden: lisans testinde satın alma/iptal/bekleme/ağ kesintisi/iade/
yeniden kurulum sınanacak; sınırlı ücretsiz demo ve tüm erişim kapıları,
çevrimdışı doğrulama süresi ve iade/tekrar deneme politikası tamamlanacak.
RTDN/Voided Purchases ve arka plan reconciliation henüz yoktur. Test sonucu
canlı içerik hakkı olarak kullanılmaz. Mevcut test kullanıcılarının erişimi
korunur; tüm içerik testte açık olmaya devam eder. Mağaza gizlilik/veri güvenliği
beyanları gerçek dağıtılan davranışa göre güncellenecek.

Bu turda yeni AAB hazırlanmadı veya Play'e yüklenmedi. Telefonda yüklü sürüm
kendiliğinden değişmez. Son paket 0.1.1+2; sonraki paket kodu en az 3 olmalı.

## Test kapsamı

Son doğrulama: `flutter analyze --no-pub` temiz; **120 Flutter testi**, **20
Node testi** ve **14 SQL testi** başarılı. Deno işlev tip kontrolü başarılı.
Android debug APK derlemesi başarılı. Bu paket mağaza lisans testi değildir;
Google Play'e yeni AAB yüklenmedi.

Node politika/handler/OAuth testleri Google HTTP yanıtlarını taklit eder.
PGlite SQL testleri hesapsız kurulum, yeniden kurulum idempotansı, RLS ve RPC
sınırları, eski veri korunması, eski doğrulama reddi ve oran sınırlarını sınar.
Mobil testler hesap gerektirmeyen checkout/restore, token eşleştirme, Auth'suz
HTTP isteği, gecikmiş işlem ve boş Play sahipliğinde durum temizlemeyi sınar.
Gerçek cihazdaki mağaza lisans testi bunların yerine geçmez.

Resmî dayanak:
- https://developer.android.com/google/play/billing/integrate
- https://developer.android.com/google/play/billing/security

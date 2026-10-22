# Play satın alma entegrasyonu — yerel test hazırlığı, 17 Ekim 2026

> **Geçersizleşen gereksinim:** Hesap/giriş ve kullanıcıya token bağlama kararı
> kaldırıldı. Aşağıdaki eski mimari tarihsel kayıttır. Güncel uygulama ve
> sunucu hesapsızdır: [accountless-purchases.md](accountless-purchases.md).

> **Güncel uzak durum:** CLI girişi tamamlandı; ödeme tabloları ve
> `verify-play-purchase` kuruldu, RLS/istemci izinleri ile kapalı HTTP yanıtı
> uzaktan doğrulandı. Canlı/test ödeme açılmadı. Ayrıntı:
> [play-backend-deployed.md](play-backend-deployed.md). Aşağıdaki dağıtım
> bekleniyor ifadeleri ilk hazırlık aşamasının tarihsel kaydıdır.

> Sonraki kurulum notu: Kullanıcı Google Cloud servis hesabını ve Supabase
> `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` secret kaydını tamamladığını, kapalı test
> şartına tabi olduğunu bildirdi. Yerel CLI proje listeleme kontrolü oturum
> olmadığını gösterdi. Yalnız ödeme şemasını atomik kuran ve tek işlevi dağıtan
> `scripts/setup-play-backend.ps1` hazırlandı; uzak çalıştırma CLI girişini bekliyor.
> Ayrıntılar ve kapalı test başlangıcı: [closed-test-start.md](closed-test-start.md).

## Kapsam ve kesin sınır

Kullanıcı tek seferlik Tam Erişim / 499 TL modelini ve yalnız Türkiye dağıtımını
seçti. Ürün kurulumu Play Console'da ilerliyor; `kaymakam_full_access` ve satın
alma seçeneği `standard` önerildi. Mağaza kayıt/etkinlik durumu araçla doğrulanmadı.

Bu çalışma **canlı satışın tamamlanması değildir**. Mobil uygulamadaki
`MembershipScreen` hâlâ `UnavailablePurchaseGateway` kullanır. Yeni adaptörün
varsayılanı kapalıdır; uygulama başlangıcına bağlanmadı. Supabase Auth başlatılmaz,
yerel `LearnerIdentity` değiştirilmez. Uzak migration/function/secret dağıtımı,
Google Cloud hesabı/anahtarı oluşturma, ödeme veya ürün etkinleştirme yapılmadı.
Yeni AAB hazırlanmadı; son yüklenebilir paket hâlâ 0.1.1+2 bootstrap paketidir.
Bu yeni kodla mağaza paketi hazırlanırsa kod en az 3 olmalıdır.

## Hazırlanan parçalar

- `play_purchase_gateway.dart`: Flutter Play Billing mağaza bağlantı adaptörü,
  mağazadan fiyat/ürün okuma, yalnız non-consumable checkout, SHA-256 hesap
  bağlama, satın alma akışı, geri yükleme ve sunucu sonuç kontrolü. Kimliği
  doğrulanmamış/anonim/oturumu bitmiş hesapla ödeme ekranı başlatılmaz. Bekleyen
  ödemenin sonradan gelen sonucu controller'a aktarılır. Timeout başarı sayılmaz.
  Token yalnız doğrulama için bellekte tutulur, log/çalışma yedeğine eklenmez.
- `verify-play-purchase`: Auth `/user` üzerinden kullanıcı doğrulaması yapan
  Edge Function. İstemciden yalnız ürün kimliği ve token kabul eder. Verilen
  kullanıcı kimliği/fiyat/makbuz nesnesini kabul etmez. 8 KB istek boyutu sınırı,
  dakika başına kullanıcı bazlı 30 sorgu sınırı ve genel hata yanıtları vardır.
- `google_play_client.mjs`: yalnız sunucudaki servis hesabıyla RS256 OAuth,
  sabit Google hedefleri, kısa süreli access token önbelleği, productsv2 sorgusu
  ve sunucuda acknowledgement. Tüketim/consume işlemi yok.
- SQL RPC: token hash'i benzersiz, sahibi ve test niteliği değiştirilemez;
  tekrarlı kayıt aynı işlem kimliğini döndürür. Daha eski sorgu yeni durumun
  üzerine yazamaz. Yalnız service_role çağırabilir. Kullanıcı kendi izinli
  kolonlarını okuyabilir; token hash'i dahi okunamaz.

### İki katmanlı satış kilidi

`PLAY_TEST_VERIFICATION_ENABLED=true` yalnız kontrollü lisans testinde sunucu
uç noktasını açar. Handler **gerçek para makbuzlarını kod düzeyinde reddeder**;
bir secret değişikliğiyle canlı satış açılamaz. Mobil yanıt ayrıştırıcısı da
`isTest=true`, doğru kullanıcı/ürün/paket/işlem kimliği ve `acknowledged=true`
ister. UI adaptöre henüz bağlanmadığı için bu turda checkout açılamaz.

Google teslimat sırası: doğrulama → kalıcı test hakkı kaydı → acknowledgement
→ Google'dan yeniden kontrol → başarı yanıtı. Ack başarısızsa başarı yanıtı
yoktur; aynı token geri yükleme ile tekrar denenebilir. Kullanıcının tekrar
ödeme yapması istenmez. Test kaydı üretim erişim hakkı olarak kullanılmamalıdır.

İade/iptal yeniden doğrulamada görülürse aynı hesaba bağlı kayıt geri alınır.
**Bu bir otomatik iade takip sistemi değildir**: henüz RTDN/webhook, periyodik
Voided Purchases taraması veya güvenli sunucu token saklama/kuyruklu ack retry
yok. Uygulama kapalıyken iadelerin işlenmesi ve teslimatın toparlanması canlı
satış öncesi tamamlanmalıdır.

## Doğrulama

- `node --test supabase/tests/*.test.mjs`: 20 test başarılı. Google OAuth
  imzası gerçekten WebCrypto ile doğrulanır; Google HTTP çağrıları sahtedir.
- `supabase/tests` içinde `npm.cmd ci --ignore-scripts` ve `npm.cmd run test:sql`:
  PostgreSQL WASM (PGlite 0.5.10) üzerinde iki migration, 5 alt senaryo + ana
  test başarılı. RLS, kolon izinleri, RPC yetkileri, sahiplik, tekrar kayıt,
  eski kayıt reddi ve rate limit sınanır. Canlı Supabase konfigürasyonu değildir.
- `npx.cmd --yes deno check supabase/functions/verify-play-purchase/index.ts`:
  başarılı. Yeni endpoint hiçbir üçüncü taraf runtime import'u gerektirmez.
- `flutter analyze --no-pub`: sorun yok. `flutter test --no-pub`: **117 test
  başarılı**, 12 yeni mobil adaptör/yanıt güvenliği testi dahil. Üyelik ekranında
  satışın hâlâ kapalı olduğu mevcut widget testi de başarılı.

SQL testi ilk çalışmada fonksiyon gövdelerinde eksik kapanış ayıracı yakaladı;
yerelde düzeltildi ve tekrar test başarılı oldu. Uzak projeye hatalı veya doğru
SQL uygulanmadı. `supabase/tests/node_modules` Git dışında; kilit dosyası tutulur.

## Sonraki dış kurulum: Google Play API erişimi

1. Google Cloud Console'da bir proje seçin/oluşturun (`Serena Kaymakam` görünen
   ad olabilir). Google Play Android Developer API'yi etkinleştirin.
2. IAM ve Yönetici → Hizmet hesapları → Hizmet hesabı oluştur (`kaymakam-billing`).
   Gereksiz Cloud Owner/Editor rolü vermeyin; Play izinleri ayrı verilir.
3. Hizmet hesabının e-posta adresini Play Console → Kullanıcılar ve izinler
   bölümünde davet edin. Erişimi yalnız Kaymakam uygulamasına sınırlandırın;
   Google dokümanındaki finansal veri/sipariş görüntüleme ve sipariş/abonelik
   yönetme izinlerini sağlayın. Yayınlama, kullanıcı yönetimi veya tüm hesap
   yöneticiliği vermeyin.
4. Özel servis hesabı JSON anahtarı gerektiğinde doğrudan Supabase Edge Function
   secrets alanına `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` olarak girilecek.
   JSON'u/parolayı sohbet, Git, public env veya mobil derlemeye koymayın.
   Bu belge anahtar oluşturma veya canlı dağıtım yapıldığı anlamına gelmez.
5. Supabase projesinde yalnız iki satın alma migration'ı sırasıyla ve kontrollü
   olarak uygulanmalı. Eski içerik migration'larını topluca `db push` etmeyin.
   Yalnız `verify-play-purchase` dağıtılmalı; eski `build-release` dağıtılmamalı.

## Canlı satış öncesi kalan kapılar

- Kalıcı doğrulanmış hesap/giriş, hesap silme akışı ve gizlilik beyanları;
  yerel çalışma kimliğinden ayrı tutma, hesap değişiminde hakları sıfırlama.
- Uygulama ömrü boyunca tek satın alma listener'ı; oturum açma/resume sırasında
  sahip olunan işlemleri yeniden doğrulama. Hazır adaptör yalnız ekranda geçici
  yaratılıp bırakılmamalı.
- Demo kapsamı ve erişim kontrolü, süre sınırlı/offline hak stratejisi,
  test haklarının üretime sızmasını engelleme. İçerik hâlâ pakete gömülü;
  bu, değiştirilmiş istemcilere karşı kopyalama koruması değildir.
- RTDN + Voided Purchases ve kalıcı tekrar deneme/reconciliation mekanizması;
  mevcut hash-only şemada tokenı sonradan Google'a soracak saklama mekanizması yok.
- Gerçek cihazda Google **lisans test kullanıcıları** ile ödeme onayı, iptal,
  bekleyen ödeme, ağ kopması, iade, yeniden kurulum/hesap değişimi sınamaları.
  Dahili test listesine eklenmek lisans test kullanıcısı olmakla aynı değildir.
- Bu kapılar tamamlandıktan sonra gerçek ödeme kabulü kod incelemesiyle açılır;
  ürün yalnız o aşamada gerekli test/yayın kapsamına uygun etkinleştirilir.

Resmî referanslar:
- https://developers.google.com/android-publisher/getting_started
- https://developers.google.com/identity/protocols/oauth2/service-account
- https://developer.android.com/google/play/billing/security
- https://supabase.com/docs/guides/functions/auth

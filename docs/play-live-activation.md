# Gerçek satışa geçiş — kalan dış kurulumlar

18 Ekim 2026. Paket `com.serenaedtech.kaymakam`, ürün `ksatolye_full_access`, Supabase `hblatgplacvdaaokxiwr`.

## Mevcut sınır

Doğrulama, iade bildirimi alıcısı ve iade taraması kodları hazır. İade şeması ve üç Edge Function hedef projeye dağıtıldı. Saatlik iade görevi kuruldu ve doğrudan HTTPS üzerinden Google Play kontrolü başarıyla çalıştırıldı. Google Cloud Pub/Sub hattı ve Play Console RTDN ayarları da tamamlandı: 18 Ekim 2026 15:12:54 (Türkiye saati) tarihli Google Play test bildirimi, Google imzası doğrulandıktan sonra sunucuda kaydedildi. Ayrıntılar `docs/rtdn-connected-2026-10-18.md`. Sunucu hâlâ `mode:test`, `acceptsRealPurchases:false` durumunda; gerçek satış açılmadı.

Herkese açık gizlilik adresi: https://serena-kaymakam-gizlilik.greenrhea513.chatgpt.site/

`setup-play-backend.ps1` yalnız ödeme şemasını kurar, eski kayıtları korur, üç işlevi dağıtır. Genel `db push`, seed veya admin kitaplığı değişikliği yapmaz. Tarihsel migration içeriklerini değiştirmeyin. SQL kurulumunun tekrarı, kurulum parmak izlerini denetler.

## 1. Google Cloud: bildirim hattı

Mevcut Google Play API projesini seç. Başka proje veya yeni ödeme hesabı açmak gerekmez.

1. **Pub/Sub → Topics → Create topic**: `kaymakam-play-events` oluştur. Varsayılan pull aboneliğine ihtiyacımız yok. Cloud ücret/kota ekranlarını incele; bu belge ücretsiz kullanım garantisi vermez.
2. Topic → **Permissions → Add principal**: `google-play-developer-notifications@system.gserviceaccount.com`, rol **Pub/Sub Publisher**. Yalnız bu topic kapsamında ver.
3. **IAM & Admin → Service Accounts → Create service account**: örneğin `kaymakam-play-push`. Bu kimlik yalnız push isteğini imzalamak içindir. JSON anahtarı oluşturma; Play satın alma API hesabına ait özel anahtarı değiştirme.
4. Pub/Sub servis aracısının push hesabı için OIDC token oluşturma iznini kontrol et. Google'ın authenticated push rehberindeki `iam.serviceAccounts.getOpenIdToken` / gerektiğinde **Service Account Token Creator** yetkisini yalnız ilgili push hesabına uygula. Aboneliği oluşturan kullanıcı da bu hesabı kullanma (`iam.serviceAccounts.actAs`) iznine ihtiyaç duyabilir. Geniş Owner rolü vermeyin.
5. **Pub/Sub → Subscriptions → Create subscription**: topic yukarıdaki; **Delivery type: Push**. **Enable authentication** açık; service account olarak push hesabını seç.
6. Endpoint ve **Audience** ikisi de, sonunda slash olmadan:
   `https://hblatgplacvdaaokxiwr.supabase.co/functions/v1/play-notifications`
   Payload unwrapping kapalı kalsın; standart Pub/Sub JSON zarfı bekleniyor.
7. Supabase → **Edge Functions → Secrets**: `PLAY_PUBSUB_SERVICE_ACCOUNT` değerine push hesabının tam `...@....iam.gserviceaccount.com` adresini koy. Bu bir kimlik adresidir; JSON anahtarı değil.
8. Play Console → uygulama → **Google Play ile para kazanın → Para kazanma kurulumu** → gerçek zamanlı geliştirici bildirimleri. Tam topic adını (`projects/GERCEK_PROJE_ID/topics/kaymakam-play-events`) gir. Tek seferlik ürünleri de içeren **tüm bildirimler** seçeneğini seç ve kaydet.
9. **Test mesajı gönder**. Sadece Console'daki “gönderildi” yeterli değildir: Supabase `play-notifications` çağrısında **204** ve Pub/Sub'da başarılı teslim görülmeli. **401** kimlik/audience; **503** eksik yapılandırma veya işleme hatası olabilir. Sahte JWT, yanlış Google hesabı veya imzasız HTTP isteği başarılı olmamalı.

Kaynak: [Play RTDN kurulumu](https://developer.android.com/google/play/billing/getting-ready), [kimliği doğrulanmış Pub/Sub push](https://docs.cloud.google.com/pubsub/docs/authenticate-push-subscriptions).

## 2. Supabase: saatlik iade kontrolü

Bu iş RTDN'ye ek güvenlik ağıdır. Gizli anahtarı sohbete veya Git'e koymayın.

1. Kurulum artık otomatik: `20261018150000_play_reconcile_auth.sql` migration'ı `prepare-play-backend.mjs` kurulumuna dahil. İlgili Edge Function dağıtıldıktan sonra `scripts/schedule-play-reconciliation.sql` yalnız hedef projede çalıştırılır.
2. Betik 64 hex karakterlik rastgele anahtarı sunucuda üretip Vault'a **play_reconcile_secret** adıyla koyar; yalnız SHA-256 özeti sunucuya kapalı tabloda tutulur. Anahtar kopyalaman veya `PLAY_RECONCILE_SECRET` Edge secret'ı oluşturman gerekmez. Tekrar kurulum mevcut anahtarı korur.
3. Cron (`pg_cron`), `http` ve mevcut Vault kullanılır. Saat başı 17. dakikaya tek adlandırılmış iş kurulur. `public.run_play_reconciliation()` yalnız veritabanı sahibi tarafından çalıştırılır; uygulama rollerine açık değildir.
4. Anahtar HTTP istek kuyruğunda saklanmaz. İlk `pg_net` denemesinde eklentinin sahibi `supabase_admin` olduğu için PUBLIC tablo izni postgres rolüyle kaldırılamadı. Bu nedenle final görev pg_net kullanmaz; yanıtta olmayan veya 200 dönmeyen çağrı görevi başarısız yapar. pg_net eklentisinin izinleri kapatılmış gibi yorumlanmamalıdır.
5. İlk kontrolü Dashboard'da çalıştır veya `select public.run_play_reconciliation();` kullan. Başarılı yanıt `{"status":"complete","processed":...}` olmalı ve aşağıdaki sorgu güncel zaman göstermeli:

```sql
select completed_at, completed_at > now() - interval '24 hours' as fresh
from public.play_reconciliation_health;
```

6. Başarısız tarama zamanı ileri taşımaz. Yetki eksikliği varsa Play API servis hesabının satın alma/finansal veri izinlerini gözden geçir. İnternetteki örnek çözümlerden kullanıcıya açık service-role anahtarı ekleme. Görev, sabit HTTPS adresine en fazla 45 saniyelik çağrı yapar; büyük taramalarda kesinti görülürse işin sürdürülme tasarımı yeniden ele alınmalı.

Tarama son 29 günü sayfalayarak işler; 100 sayfalık güvenlik sınırında tamamlayamazsa başarılı saymaz. Uzun kesinti/büyük hacimde işin devamlılık tasarımı yeniden değerlendirilmelidir. `completed_at` eskimesi ve Pub/Sub teslim hataları için işletim alarmı da kurulmalı; bu çalışmada harici alarm hizmeti bağlanmadı.

Kaynak: [Supabase Cron](https://supabase.com/docs/guides/cron), [doğrudan HTTP eklentisi](https://supabase.com/docs/guides/database/extensions/http), [Google Voided Purchases API](https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.voidedpurchases/list).

## 3. Cihazda kabul testi

- Play üzerinden yeni test AAB'sini yükle; lisans test hesabını kullan. Gerçek ödeme yöntemi çıkarsa iptal et.
- Test satın alımı sonrası kilit açılır; uygulama hesabı istenmez.
- Uygulamayı tamamen kapat, interneti kes ve yeniden aç: geçerli erişim aynı telefon açılışında korunmalı. Telefonu yeniden başlatınca internetle doğrulama gerekmeli.
- Süresi geçmiş kayıt, bozulmuş kayıt veya başka kurulumdan kopyalanmış kayıt kilit açmamalı. Otomatik testler Flutter protokolünü kapsar; Android Keystore gerçek cihaz kontrolü ayrıca gereklidir.
- Lisans test siparişini Play Console'da iptal/iade et. Bildirim/tarama işlendikten sonra çevrimiçi geri yükle: erişim kapanmalı; eski bildirim tekrar oynatılsa da açılmamalı. Çevrimdışı cihazda iptal anlık uygulanamaz; azami kayıt süresi 24 saattir.
- Aynı Play hesabında yeniden kurup geri yükle. Çalışma geçmişi otomatik gelmez; kullanıcı yedeği ayrıdır.
- Diğer Play hesabına geçişte başarılı boş geri yükleme eski erişimi temizlemeli. Play çoklu hesap davranışını cihazda kontrol et.

## 4. Canlı mod — en son

Gizlilik URL'si, mağaza beyanları, RTDN, saatlik kontrol ve yukarıdaki testler doğrulandıktan sonra `PLAY_LIVE_BILLING_ENABLED=true` sunucu secret'ı kontrollü olarak açılır. Son başarılı tarama 24 saatten eskiyse sunucu yeni doğrulamaları kapalı tutar. Bu bayrak tek başına mağazada uygulamayı yayınlamaz.

Sonraki adayın Play versionCode değeri daha önce yüklenenden büyük olmalı. Canlı aday için:

```powershell
& .\scripts\build-play-license-test.ps1 -Live -PrivacyPolicyUrl 'https://GERCEK-HERKESE-ACIK-ADRES/'
```

Varsayılan (parametresiz) komut hâlâ **test** paketidir. Canlı seçenek, HTTPS politika sayfasını ve sunucunun canlı hazırlık yanıtını kontrol etmeden derlemez; test/canlı bayrakları birbirini dışlar. Betik Play'e yükleme/yayın yapmaz. Canlı aday gerçek tahsilat yapabilir; önce lisans test hesabıyla kontrollü doğrulama gerekir.

Eski test AAB'leri sunucu canlı moda geçince uyumsuzluk nedeniyle yeni ödeme başlatamaz; bu beklenen korumadır. Test/canlı paket geçişini aynı yayın planında yap. Acil durumda `PLAY_LIVE_BILLING_ENABLED=false` yeni gerçek işlemlerin doğrulanmasını durdurur; kullanıcıya açık satış varken uzun süre kapalı bırakmak satın alımları teslim edememeye yol açar. Sorunda önce yeni satın alma akışını/mağaza dağıtımını kontrollü durdur, mevcut alıcılar için operasyon planını uygula.

Sunucu doğrulaması ve şifreli kısa süreli kayıt, değiştirilmiş/root'lu cihazlarda paket içindeki içeriğin kopyalanmasını mutlak biçimde engellemez. İçerik bu sürümde uygulamaya gömülüdür; “kırılamaz koruma” iddiası yoktur.

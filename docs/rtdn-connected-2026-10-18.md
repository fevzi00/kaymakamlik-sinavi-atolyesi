# Google Play anlık bildirim hattı tamamlandı

18 Ekim 2026. AAB yeniden üretilmedi/yüklenmedi, mobil uygulama ve onaylı soru bankası değiştirilmedi. Gerçek satış açılmadı.

## Kurulan kaynaklar

- Google Cloud: `serenaedtech-kym` (SerenaEdTech-KYM), mevcut kullanıcının projesi.
- Topic: `projects/serenaedtech-kym/topics/kaymakam-play-events`.
- Topic kapsamında yalnız `google-play-developer-notifications@system.gserviceaccount.com` için **Pub/Sub Publisher** rolü eklendi. Proje sahibi/yönetici yetkisi verilmedi.
- Anahtarsız push kimliği: `kaymakam-play-push@serenaedtech-kym.iam.gserviceaccount.com`. Mevcut `kym-billing` kimliğine veya JSON anahtarına dokunulmadı. Yeni push hesabına proje rolü ya da JSON anahtarı verilmedi.
- Abonelik: `projects/serenaedtech-kym/subscriptions/kaymakam-play-push`, aktif.
- Push URL ve OIDC audience: `https://hblatgplacvdaaokxiwr.supabase.co/functions/v1/play-notifications`.
- Kimlik doğrulama etkin; payload unwrapping kapalı; varsayılan Pub/Sub zarfı korunuyor.
- Ack deadline 60 saniye; retry backoff 10–600 saniye; mesaj saklama 7 gün; abonelik kendiliğinden süresi dolmayacak şekilde ayarlı. Dead-letter hattı bu çalışmada eklenmedi.
- Supabase `PLAY_PUBSUB_SERVICE_ACCOUNT` yukarıdaki push kimliğine ayarlandı. Bu değer açık kimlik adresidir; özel anahtar değildir.
- Play Console → Para kazanma kurulumu: anlık bildirimler açık, yukarıdaki topic kaydedildi; **abonelikler, geçersiz satın alma işlemleri ve tüm tek seferlik ürünler** seçildi. Alternatif faturalandırma ve satış ayarları değiştirilmedi.

Yeni izinler, kullanıcıya kaynak/kimlik/kapsam açıklanarak alınan tek açık onaydan sonra uygulandı. Pub/Sub kimliğinin gerekli OIDC izni mevcut platform yetkileriyle çalıştı; ayrıca Token Creator veya geniş proje rolü eklemeye gerek kalmadı.

## Uçtan uca kanıt

Play Console'daki gerçek **Test bildirimi gönder** düğmesi kullanıldı. Başarı yalnız yayınlama mesajına dayanmıyor:

`public.play_notification_health.last_test_at` = `2026-10-18 12:12:54.661644+00` = **18 Ekim 2026 15:12:54 Türkiye saati**.

Bu alan yalnız Google OIDC imzası/audience/issuer/e-posta ve uygulama paket adı doğrulanmış test bildirimi geldikten sonra sunucu tarafından yazılır. JWT, mesaj gövdesi veya satın alma belirteci bu tabloda tutulmaz. Genel uygulama kullanıcıları işaret koyamaz ve tabloyu okuyamaz. Test, satın alma veya iade işlemi oluşturmadı.

Kayıt şeması: `20261018160000_play_notification_health.sql`; idempotent kurucuya parmak izli v5 olarak eklendi. Eski migration parmak izleri değişmedi. Sağlık kaydı yazılamazsa HTTP 503 ile yeniden teslim istenir, sahte başarı verilmez.

Doğrulama: **28 Node testi + 18 SQL entegrasyon testi**, Deno tip kontrolü başarılı. Flutter kodu değişmediği için bu çalışmada tekrar AAB/Flutter testi çalıştırılmadı.

Salt okunur işletim kontrolü:

```sql
select
  (select last_test_at from public.play_notification_health where singleton) as last_authenticated_test,
  public.is_play_reconciliation_fresh() as refund_sweep_fresh;
```

Bildirim hattının test mesajını teslim etmesi, son mobil pakette satın alma/iade kabul testinin yapıldığı anlamına gelmez. Saatlik kontrol ve RTDN birlikte kuruldu; son cihaz testi gerçek satıştan önce hâlâ gerekli.

## Play Console'da görülen yayın durumu

Geliştirici: Serena Ed-Tech; uygulama: `com.serenaedtech.kaymakam`.

- Gizlilik politikası görevi tamamlanmış görünüyor (kullanıcı kaydetti).
- Kontrol panelinde uygulama kurulum görevleri **1/11**; giriş/erişim bilgileri, reklam, içerik derecelendirmesi, hedef kitle, veri güvenliği, resmî kurum/finans/sağlık beyanları, kategori/iletişim ve mağaza girişi görevleri henüz eksik.
- Kapalı test, bu kurulum adımları tamamlanana kadar kilitli; kayıtlı kapalı test kullanıcısı **0**.
- Console en az **12 kullanıcıyla 14 gün** kapalı test gösteriyor. Üretim başvurusu kapalı.
- Bu tespitler okunarak kaydedildi; bu çalışmada formlar geliştirici adına beyan edilip gönderilmedi veya üretim yayını yapılmadı.

Sonraki iş mağaza kurulum beyanlarını/görsellerini tamamlayarak kapalı testin açılabilmesini sağlamak. Telefon/tablet kabul testleri test döneminde yapılacak. Eski 0.1.7+8 lisans testi AAB'si aynı kaldı.

Kaynaklar: [Google Play RTDN kurulumu](https://developer.android.com/google/play/billing/getting-ready), [Pub/Sub imzalı teslim](https://docs.cloud.google.com/pubsub/docs/authenticate-push-subscriptions). Doğru nihai yayın durumu için bu dosya önceki hazırlık belgelerindeki “RTDN bekliyor” notlarını günceller.

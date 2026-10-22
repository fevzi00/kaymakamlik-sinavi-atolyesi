# Supabase satın alma hazırlığı — 17 Ekim 2026

> **Güncel karar:** Supabase Auth hesabı/giriş gerekmiyor ve oluşturulmuyor.
> Bu ilk hazırlık belgesinin hesap gereksinimleri artık geçerli değil.
> Hesapsız uygulama ve dağıtım: [accountless-purchases.md](accountless-purchases.md).

> Uzak kurulum tamamlandı: [play-backend-deployed.md](play-backend-deployed.md).
> Aşağıdaki uygulanmadı/dağıtılmadı notları ilk hazırlık aşamasına aittir.
> Satın alma henüz mobil uygulamaya bağlanmadı ve satış açılmadı.

> İlk hazırlık kaydıdır. Aynı gün eklenen test-only Edge Function, mobil mağaza
> adaptörü, SQL RLS testleri ve güncel kalan işler için
> [play-purchase-integration.md](play-purchase-integration.md) belgesine bakın.
> Uzak dağıtım ve canlı satış hâlâ yapılmadı.

Kullanıcının oluşturduğu proje: `hblatgplacvdaaokxiwr`.
Public bağlantı bilgileri Git dışındaki `env/kaymakam.supabase.local.json`
dosyasında. Anahtarın mesajdaki son `\_` gösterimi Markdown kaçışı olarak
normalize edildi; gerçek son karakter `_`. Salt okunur `/auth/v1/settings`
isteği HTTP 200 döndü. Kullanıcı, tablo, oturum veya ödeme oluşturulmadı.

## Bu turda hazırlanmış ama yayına alınmamış kod

- `BackendConfiguration` HTTPS adres ve publishable anahtar türünü doğrular.
  Mobil uygulamanın başlangıcına bağlanmadı, çevrimdışı kimlik korunur. Örnek
  yapılandırma tek başına kullanıcı oturumu veya satın alma hakkı sağlamaz.
- `20261017120000_play_purchase_access.sql`: yalnız sunucu yazabilen, kullanıcının
  yalnız kendi sonuçlarını okuyabildiği RLS tablosu. Token hash'i dahi istemciye
  SELECT edilmez; ham token ve servis anahtarı tutulmaz. Eski content/entitlements
  tablolarını değiştirmez. SQL henüz PostgreSQL üzerinde yürütülüp test edilmedi.
- `_shared/play_purchase_policy.mjs`: Google productsv2 yanıtında ürün/hesap
  bağlama, ödeme durumu, iade miktarı, tüketim, test satın alımı ve acknowledgement
  kontrolleri. Google'a sabit uygulama/host ile sorgu yardımcısı. Bunlar **tam bir
  Edge Function değildir**; uygunluk kontrolü tek başına erişim açmaz.
- Node testleri gerçek ödeme yapmadan güvenlik reddi senaryolarını sınar.

## Henüz olmayan ve canlı satıştan önce gerekenler

1. Kalıcı Supabase kullanıcı hesabı/giriş akışı. Cihazdaki `local_user` satın alma
   sahibi olarak kullanılmayacak; yerel ilerleme başka kullanıcıya taşınmayacak.
2. Play Console tek seferlik ürün: önerilen kimlik `kaymakam_full_access`, görünen
   ad `Tam Erişim`, Türkiye fiyatı 499 TL. Bu kimlik henüz mağazada oluşturulmuş
   sayılmaz. Abonelik veya tüketilebilir jeton olarak kurulmayacak.
3. Google Play Developer API için yalnız bu uygulamaya gerekli yetkileri olan
   servis hesabı; özel anahtarı sohbetten değil sunucu secrets alanından yönetme.
4. Kimliği doğrulanmış istek işleyicisi, Google OAuth, tekrar-token sahipliği,
   atomik kayıt ve acknowledgement, yeniden deneme/rate limit; aynı token başka
   hesaba aktarılamaz. Satın alma iadesi/iptali için bildirim ve yeniden doğrulama.
5. Play Billing mobil entegrasyonu, geri yükleme ve doğrulanmış hakla açılan demo
   sınırları. Sunucu hatası/bekleyen ödeme ücretsiz erişimi bozmamalı.
6. Canlı SQL ve function dağıtımı açık onay/yerel CLI oturumu ile yapılacak.
   Tüm eski migration dosyalarını yeni projeye körlemesine göndermeyin. Eski
   `build-release` işlevi ödeme işlevi değildir ve bu akışta dağıtılmayacak.
7. SQL RLS izolasyon testi, mağaza lisans testleri, iade/yeniden kurulum ve gerçek
   cihaz testleri. Bu aşamalar bitmeden “ödeme hazır” veya “sunucu kuruldu” denmez.

Gizli anahtar, veritabanı parolası veya servis hesabı JSON'u mobil derlemeye,
Git'e ya da sohbete eklenmez. Publishable anahtar yönetici anahtarı değildir.

Referanslar:
- https://supabase.com/docs/guides/getting-started/api-keys
- https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.productsv2

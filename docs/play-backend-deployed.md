# Kaymakam Supabase ödeme kurulumu — 17 Ekim 2026

> **Sonraki karar:** Uygulama hesabı tamamen kaldırıldı. Aşağıdaki hesap bağlı
> kurulum tarihsel kayıttır; eski tablolar korunur ama yeni işlev kullanmaz.
> Güncel hesapsız kod/uzak kurulum ve kalan işler:
> [accountless-purchases.md](accountless-purchases.md).

Kullanıcı yerel Supabase CLI girişini tamamladığını bildirdi. `projects list`
üzerinden `hblatgplacvdaaokxiwr` / **kaymakam** projesine erişim doğrulandı.
Diğer projeler değiştirilmedi. Yerel `supabase link` yapılmadı; tüm uzak
komutlarda hedef proje açıkça belirtildi.

## Uygulanan uzak değişiklikler

`scripts/setup-play-backend.ps1` ile yalnız iki ödeme migration'ı atomik
kurulumda uygulandı:

- `public.play_purchase_access`
- `public.play_verification_rate`
- `public.record_play_purchase_access(...)`
- `public.take_play_verification_slot(uuid)`
- Tekrar kurulumu kaydeden, istemciye kapalı `billing_installation.versions`.

Kurulum `billing_schema_ready` döndürdü. Kaynak fingerprint:
`d904b59c380d4f2d270aac34efb6b822ac5d4439a52bd08591a26d6e0e58f6d4`.

Yalnız `verify-play-purchase` Edge Function API ile dağıtıldı. CLI function
listesi **ACTIVE**, sürüm **1**, `verify_jwt=false` bildirdi. Handler etkinleştiği
zaman kullanıcı JWT'sini Auth `/user` üzerinden doğrular; gateway'in eski JWT
kontrolü bu nedenle kapalıdır. Eski `build-release` dağıtılmadı. Secret değeri
okunmadı; yalnız secret listesinde `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` adının
bulunduğu kontrol edildi.

## Uzaktan doğrulama sonucu

Tek SELECT ile alınan sonuç:

```json
{
  "client_can_call_server_rpc": false,
  "client_can_grant_access": false,
  "client_can_read_token": false,
  "purchase_records": 0,
  "rls_enabled": true
}
```

Kimliksiz POST `{}` isteği HTTP **503** ve
`{"error":"purchase_verification_disabled"}` döndürdü. Node fetch ve Windows
PowerShell 5.1 `-VerifyOnly` kontrolü başarılı. Gerçek veya test ödeme işlemi,
kullanıcı hesabı, ödeme kaydı oluşturulmadı.

İlk CLI çalışması `db query` için gerekli `--linked` seçeneğinin eksikliğinde
SQL çalıştırmadan durdu; betik düzeltildi. Ardından SQL ve function dağıtımı
başardı. Windows PowerShell'in HTTP hata gövdesini farklı döndürmesi nedeniyle
son smoke check ilk seferde başarısız raporlandı; bu kontrol düzeltildi ve
yeniden dağıtım yapmadan `-VerifyOnly` ile doğrulandı.

## Mevcut sınırlar ve sıradaki işler

`PLAY_TEST_VERIFICATION_ENABLED` açılmadı. Sunucu kodu gerçek para makbuzlarını
zaten reddeder. Bu dağıtım Google OAuth, servis hesabının Play yetkileri veya
gerçek satın alma makbuzu ile uçtan uca doğrulama yapıldığı anlamına gelmez.
Bu kontroller hesap girişi ve lisans test akışı bağlanınca yapılacak.

Mobil uygulamada hâlâ `UnavailablePurchaseGateway` kullanılıyor. Son AAB
`0.1.1+2`; bu turda uygulama derlemesi oluşturulmadı veya Play'e yüklenmedi.
Sıradaki uygulama işleri: kalıcı hesap/giriş ve silme, app-scoped satın alma
dinleyicisi, geri yükleme, demo/hak kontrolleri ve iade/yeniden deneme takibi.
Yerel çalışma kimliği bulut kullanıcı kimliğiyle değiştirilmemeli.

Kullanıcı 12 kapalı test katılımcısını toplamaya devam ediyor. Kapalı test henüz
başladı sayılmaz; katılım tarihleri/sayısı doğrulanmadı. Rehber:
[closed-test-start.md](closed-test-start.md).

İçerik kütüphanesi, yayınlı sorular, çalışma verileri ve imza anahtarı değiştirilmedi.

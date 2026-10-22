# Google Play ürün kurulumu için test sürümü — 17 Ekim 2026

Kullanıcı satıcı profilini tamamladı; Play Console tek seferlik ürün eklemek
için yüklenen pakette faturalandırma izni istedi.

## Değişiklik

- Sürüm `0.1.1+2` (ilk yüklenen sürüm `0.1.0+1`).
- Ana Android manifestinde `com.android.vending.BILLING` izni açıkça tanımlı.
- Flutter'ın `in_app_purchase` paketi eklendi. Çözümlenen sürümler:
  `in_app_purchase 3.3.1`, `in_app_purchase_android 0.5.4`; Android eklentisi
  Google Play Billing Library `8.0.0` kullanıyor.
- Yayın paket adı ve upload anahtarı değiştirilmedi.
- Üyelik ekranı hâlâ `UnavailablePurchaseGateway` kullanıyor; ürün kimlikleri
  boş. Satın alma/geri yükleme başlatılmaz, ücret alınmaz, mevcut erişim korunur.
- İçerik, kullanıcı kayıtları ve Supabase uzak projesi değiştirilmedi.

Bu yalnız mağaza ürün kurulumunun ön koşuludur. Gerçek satın alma akışı,
sunucuda doğrulama, kullanıcı eşleme, hak yönetimi, iade/iptal takibi ve demo
sınırları tamamlandı anlamına gelmez. Apple tarafında derleme/test yapılmadı.

## Yerel doğrulama sonucu

- `flutter analyze --no-pub`: sorun yok.
- `flutter test --no-pub`: 105 test başarılı; üyelik ekranının satın alma
  başlatamadığı ve geri yüklemenin kapalı olduğu test dahil.
- `flutter build appbundle --release --no-pub`: çıkış kodu 0, 257,4 saniye.
- AAB: 61.085.951 bayt; SHA-256
  `21255948E19078C9EE538B92B096C8A846DCB07110BEBD96B493EF9199CA8D9B`.
- Birleşmiş release manifesti: sürüm kodu 2, sürüm 0.1.1, doğru paket adı,
  BILLING izni ve Billing Client sürüm meta verisi doğrulandı. AAB içindeki
  manifestte de izin, paket adı, sürüm adı ve Billing meta veri adı mevcut.
- `jarsigner -verify`: jar verified. Önceki pakette de görülen kendinden imzalı
  sertifika/zaman damgası ve JDK 25 JarInputStream sıralama uyarıları mevcut.
  Upload sertifikası SHA-256 önceki sürümle aynı:
  `35:6C:D6:38:14:05:80:19:5D:C1:57:24:91:84:74:2F:5D:F7:1A:12:28:2D:B8:8A:E0:D9:CE:01:4C:85:4E:E2`.
- AAB içindeki onaylı içerik SHA-256 kaynakla ve önceki sürümle aynı:
  `FA0CF788CA0B9E3F29113CC36A4729231780FD534F68EC9F98B85A721F8BB300`.
  Pakette `.jks`, `.keystore` veya `key.properties` yok.

Bu yeni sürüm henüz Play'e yüklenmedi ve fiziksel cihazda denenmedi. Play
Console uyarısının kalkması, yeni AAB işlendikten sonra kullanıcı tarafından
doğrulanacak.

## Play Console adımları

1. Play Console → Kaymakam → Test edin ve yayınlayın → Test → Dahili test.
2. Yeni sürüm oluşturun ve `apps/kaymakam_app/build/app/outputs/bundle/release/app-release.aab`
   dosyasını yükleyin. Kod `2`, sürüm `0.1.1`, paket
   `com.serenaedtech.kaymakam` olmalıdır.
3. Play'in dosyayı işlemesini bekleyin. Ürünler → Tek seferlik ürünler sayfasını
   yeniden açın. Yalnız ürün ekranını açmak için üretim yayını yapmayın.
4. `kaymakam_full_access` kimlikli, Tam Erişim adlı tek seferlik ürünü hazırlayın.
   Türkiye fiyatı 499 TL. Satın alma seçeneği sorulursa `standard`, tür satın
   alma (kiralama değil). Şimdilik taslak bırakın; ürün/ödeme testleri sonraki adım.
5. Dahili test güncellemesi dağıtılırsa uygulamayı kaldırmadan Play üzerinden
   güncelleyin; çalışma kayıtlarının ve çevrimdışı açılışın korunduğunu kontrol edin.

Resmî kaynaklar:
- https://developer.android.com/google/play/billing/getting-ready
- https://pub.dev/packages/in_app_purchase
- https://support.google.com/googleplay/android-developer/answer/16430488?hl=tr

# 0.1.6+7 — ücretsiz atölyeler ve tasarım düzenlemeleri

18 Ekim 2026. Kullanıcının yeni erişim ve tasarım talebinin uygulaması.
0.1.5'in ücretsiz kapsam ve canlı tema kararlarının yerine geçer.
Soru üretimi kapalıdır; içerik paketi ve kullanıcı kayıtları değiştirilmedi.

## Ücretsiz erişim

- Normal altı öğrenme modu: yalnız Anayasa Hukuku ve Atatürk İlkeleri ve
  İnkılap Tarihi. Her ders/mod için `max(10, havuz ~/ 20)` mevcut soru seçilir.
  Gerçek havuz 10'dan küçükse olmayan soru üretilmez; yalnız mevcutlar açılır.
  Şu anki onaylı bankanın bu 12 havuzunun tamamı en az 10 soru içerir:
  **her modda 10, ders başına 60, toplam 120 farklı soru**.
- Kalite/dokümantasyon doluluğu ve alt konu çeşitliliği gözeten sabit seçim
  korunur. Bu bir uzman doğruluk garantisi değildir. Havuzun sıralanması veya
  uygulamanın yeniden açılması ücretsiz soru sayısını büyütmez.
- Günlük Mozaik herkese ücretsiz: tüm derslerden rastgele 20 soru.
- Normal Mozaik Atölye: iki ücretsiz dersin tüm seviyeleri ve uygun soru havuzu
  ücretsiz. Normal modlardaki %5 / en az 10 sınırı bu atölyelere uygulanmaz.
- Diğer derslerin normal modları ve Mozaik atölyeleri ile bölüm denemeleri
  Premium olarak kalır. Kilitli doğrudan rotalar da kontrol edilir.
- Atölyeler hâlâ 6 çoktan seçmeli + 6 doğru/yanlış + 6 boşluk + 2 pusula içerir.
  Günlük puan, normal puan ve günde bir kez görev/seri kazanımı ayrımı korunur.
  Ücretsiz atölye erişimi diğer normal çalışma havuzlarına ek ID açmaz.

## Görünüm ve akış

- Konu/mod başlıklarındaki “uygun soru” adetleri kaldırıldı. Oturumun hazır
  olma kontrolü ve boş modların başlatılmaması korunur.
- Canlı tema: şeftali zemin `#FFE4D4`, koyu mor ana vurgu `#56358C`;
  mercan, lila, turkuaz ve kehribar mod yüzeyleri. Açık/koyu temanın mevcut
  paleti korunur; aynı düğmeyle üç tema arasında geçilir.
- Ortak temalı basma katmanı: Filled/Elevated/Outlined/Text/Icon düğmeleri,
  InkWell kartları, seçim çipleri ve alt gezinme. Devre dışı kontrol etkileşime
  girmez. Ek tıklama dinleyicisi eklenmedi; işlemler çift tetiklenmez.
- Premium ekranı: kısa faydalar, tek fiyat kartı, Google Play'den gelen fiyat
  ve koşullar, satın alımı geri yükleme; ücretsiz kapsam ve test ayrıntıları
  açılır bölümlere taşındı. Başlangıçtaki otomatik boş geri yükleme mesajı
  gereksiz yere gösterilmez; kullanıcının istediği işlemin sonucu gösterilir.
- Karar Pusulası: cevap + eminlik → “Pusulamı kontrol et” → açıklama ve
  “Devam et” → sonraki soru. Aradaki ayrı cevabı kaydet adımı kaldırıldı.
  Checkpoint, tek olay kaydı ve puan değerlendirmesi korunur.

## Satış sınırları

Bu bir **dahili/kapalı test** paketidir. Ürün hâlâ `ksatolye_full_access`,
Android kimliği `com.serenaedtech.kaymakam`. Mağaza ürünü, fiyat ayarı, sunucu
doğrulama ayarları veya kullanıcı satın alımları değiştirilmedi.
Test kartı kontrol uyarısı ve onay diyaloğu korunur. Gerçek ücret tahsilatı
açılmadı; bu çalışma canlı ödeme doğrulamasını veya mağaza yayını tamamlamaz.
Mevcut test sürümünde ücretsiz kullanıcıda da reklam gösterilmediği belirtilir;
reklam SDK'sı eklenmedi. Uygulama hesabı/giriş gerekmemeye devam eder.

## Doğrulama

Testler gerçek onaylı bankada 120 ID sınırını, iki ücretsiz dersin üç seviyesini,
ücretsiz günlük 20 soruluk oturum/puan kaydını, diğer derslerin kilidini,
pusulanın tek devam adımını, satın alma/geri yükleme korumalarını ve üç temada
dar ekran / %150 yazı boyutunu kapsar. Görsel test çıktıları:
`apps/kaymakam_app/build/design-review/`.

Paket hazırlama: `scripts/build-play-license-test.ps1`.
Paket yolu: `apps/kaymakam_app/build/app/outputs/bundle/release/app-release.aab`.
Bu komut analiz, bütün Flutter testleri, imza, manifest ve paket içeriği
doğrulamasını yapar; Play Console'a yükleme yapmaz.

İmzalı **0.1.6+7** AAB başarıyla oluşturuldu (yaklaşık 59 MB).
SHA256: `D3D0F95724967376D40AE1FF62A7EFC2019041609D53DF64D08DD6501AA5BBFD`.
Paket kimliği, sürüm, mevcut upload sertifikası, BILLING/INTERNET izinleri,
HTTPS ayarı ve gömülü onaylı içerik doğrulandı. JDK'nın bilinen sertifika /
zaman damgası / JarInputStream notları sürüyor; imza kontrolü başarılı.
Play'e yüklenmedi; gerçek cihaz kontrolü kullanıcının güncellemesinden sonra.

- `flutter analyze --no-pub`: hata/uyarı yok.
- Tüm **138 Flutter testi başarılı**. Eski konu başlığı testinin beklediği
  sayılı metinler yeni görünüme uyarlandı.
- Üç tema ve %150 yazı testleri tamamlandı; fiyat alanı dahil Premium,
  ana ekran ve basılı düğme önizlemeleri görsel olarak incelendi.
- Soru paketi SHA256 (değişmedi):
  `FA0CF788CA0B9E3F29113CC36A4729231780FD534F68EC9F98B85A721F8BB300`.
- Görsel testteki fiyat bir yerel mağaza fixture'ıdır; gerçek uygulama fiyatı
  mağazadan okur. Gerçek ödeme veya geri yükleme işlemi bu çalışmada yapılmadı.

## Telefonda kısa kontrol

1. Yeni AAB'yi mevcut kapalı/dahili test kanalına yükleyip telefonda güncelle.
   Bu çalışma otomatik yükleme yapmaz; önceki Play sürümü kendiliğinden değişmez.
2. Tam Erişim → Test sürümü bilgileri → Demoyu önizle ile ücretsiz görünümü
   dene. Satın alım silinmez; anahtarı kapatınca doğrulanmış erişim geri gelir.
3. İki ücretsiz dersin normal modları, üç Mozaik seviyesi ve günlük görevi aç.
   Ekonomi gibi diğer derslerin normal mod/atölyesinde Premium kilidini doğrula.
4. Pusulada cevabı ve eminliği seç: kontrol → açıklama → tek Devam et.
5. Üç temayı değiştir; düğmeler, konu başlıkları, Premium ve puan geçmişini dene.
   Test kartı görünmeyen hiçbir ödeme ekranında gerçek ödeme yapma.

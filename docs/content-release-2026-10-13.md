# Kullanıcı onaylı içerik yayını — 13 Ekim 2026

Kullanıcı bütün soruları kontrol ettiğini ve onaylıları uygulamaya yayımlamayı istediğini bildirdi. Ortak bankanın 807. revizyonunda 1129 aktif onaylı, 53 arşiv, sıfır taslak ve sıfır düzeltme bekleyen kayıt vardı. Bütün onaylılar mevcut teknik yayın denetimini geçti. Hiçbir yeni onay verilmedi, soru metni değiştirilmedi.

## Paket

- Yayıncı: `kaymakam-752fe5ca-a5b0-4fc4-8672-edaec3e95873`
- Sürüm: **2**, tam onaylı seçim (1129 kayıt).
- SHA-256: `9a68c3940d1de75f46bd0466f388f1e4aae99ffb96c24f863bccd0908c61173a`
- Kayıt: `.local/releases/kaymakam-752fe5ca-a5b0-4fc4-8672-edaec3e95873-v2.json`
- Yayın öncesi bankanın tam yedeği: `.local/releases/library-before-v2-807.json`; ortak kayıt servisi ayrıca önceki kopyayı korur.
- Uygulamadaki dosya: `apps/kaymakam_app/assets/content/approved-kaymakam.json`.

| Mod | Onaylı içerik |
| --- | ---: |
| Çoktan seçmeli | 192 |
| Doğru / yanlış | 187 |
| Boşluk doldurma | 186 |
| Bilgi kartları | 186 |
| Önce Hatırla | 187 |
| Karar Pusulası | 191 |

Bilgi Akışı ayrı yeni soru üretmez; aynı 186 bilgi kartını okuma görünümünde sunar.

| Ders | Onaylı içerik |
| --- | ---: |
| Anayasa Hukuku | 314 |
| İdare Hukuku | 58 |
| Türkiye'nin İdari Yapısı | 36 |
| Türkiye'de Mahalli İdareler | 156 |
| Ekonomi | 228 |
| Atatürk İlkeleri ve İnkılap Tarihi | 173 |
| Türkiye'nin Sosyo-Ekonomik Yapısı | 164 |

## Uygulamada yükleme

Yeni sürüm ilk açılışta bu onaylı paketi mevcut atomik mobil yükleyiciyle yükler. Önceki sürümün soru kimlikleri aynı kalır. Aynı sürüm tekrar açılışta kopya kayıt oluşturmaz; eksik yerel kopya onarılabilir. Kullanıcı daha yeni bir paketi elle yüklemişse gömülü eski paket onu düşürmez. Paket, yalnız aynı yayıncıya ait aktif içerik seçimini günceller; diğer paketler, çalışma kayıtları, soru işaretleri ve Bilgi Akışı kayıtları korunur.

Yeni kurulumda onaylı paket demo eklemeden önce yüklenir. Önceden var olan demo/diğer içerikler silinmez. Yükleme hatasında mevcut banka korunur ve uygulama kullanıcıya yeniden yükleme bildirimi gösterir. Gömülü dosya açıkça yayımlanmış onaylı içeriklerin anlık görüntüsüdür; sonraki admin onayları kendiliğinden dosyaya eklenmez.

`scripts/publish-approved-mobile.mjs`: localhost ortak bankayı alır, bütün aktif onaylıları mevcut dışa aktarıcıyla doğrular, sürümlü dosya/yedek oluşturur, sunucuda revizyon karşılaştırmasıyla yayıncı sürümünü kaydeder ve uygulama asset'ine kopyalar. Her çalıştırma yeni yayın sürümü oluşturur; içerik onayı veya eksik engel temizleme yapmaz.

Bu turda Android cihaz bağlı değildi. Güncel APK kullanıcı tarafından kurulmalı veya Android Studio/emülatörden `flutter run` ile uygulama yeniden açılmalıdır. Onaylı paketin manuel JSON yükleme yolu da kullanılabilir. Store dağıtımı, sunucu yayını veya gerçek cihaz kurulumu bu işlemle yapılmış sayılmaz.

## Doğrulama

Gerçek 1129 kayıt Dart sözleşmesi/checksum denetiminden ve veritabanı yükleme testinden geçti. 186 bilgi kartı Bilgi Akışı havuzunda görüldü. Tekrar açılış, daha yeni sürüme dokunmama, soru/Bilgi Akışı işaretlerini koruma, başka içerikleri koruma ve bozuk dosyanın mevcut bankayı değiştirmemesi test edildi. Android debug APK bu asset ile oluşturulur.

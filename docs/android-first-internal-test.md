# İlk Android dahili test — 17 Ekim 2026

> Tarihsel kayıt: Kullanıcı bu ilk sürümü Play dahili testine yükleyip telefonuna
> kurduğunu bildirdi. Aşağıdaki yüklenmedi ifadeleri ilk paket hazırlanırken
> kaydedilen durumu anlatır. Faturalandırma izinli ikinci sürümün güncel notları:
> [android-billing-bootstrap.md](android-billing-bootstrap.md).

## Son durum: dahili teste yüklenecek AAB hazır

Kullanıcı SDK Command-line Tools kurulumunu ve imza parolalarının yedeğini
tamamladığını bildirdi. Yeniden kontrolde Android toolchain başarılı ve tüm
Android lisansları kabul edilmiş görünüyor. `flutter build appbundle --release
--no-pub` bu kez **çıkış kodu 0** ile tamamlandı (22,8 saniye, 57,7 MB).
Aşağıdaki önceki cmdline-tools blokajı giderilmiştir.

Son dosya: `apps/kaymakam_app/build/app/outputs/bundle/release/app-release.aab`.
Kimlik `com.serenaedtech.kaymakam`, sürüm `0.1.0`, versionCode `1`, target SDK
`36`. JAR imza doğrulaması başarılı; upload sertifikası öncekiyle aynı. AAB
içindeki onaylı içerik SHA-256 değeri kaynakla aynı ve gizli imza dosyaları
pakete dahil değil. AAB SHA-256 değeri alttaki kayıtla değişmedi.

Bu turda uygulama kodu/sorular değiştirilmedi, yeni anahtar üretilmedi. Son kod
test çalışması 102/102 başarılı ve analiz temizdi; bu turda Android araç zinciri,
release derlemesi ve paket bütünlüğü yeniden doğrulandı. Anahtar `.jks` dosyasının
da parola yapılandırmasıyla birlikte ayrı güvenli konumda bulunması gerekir.

Google Play'e henüz yükleme yapılmadı; mağazadan gerçek cihaz kurulumu ve kabul
kontrolleri bekliyor. Hazır olan **dahili test paketi**dir; ödeme, demo sınırları
ve herkese açık yayın tamamlanmış değildir.

Kullanıcı tarafından belirlenen kalıcı yayın kimliği: `com.serenaedtech.kaymakam`.
Geliştirme kurulumu `com.example.kaymakam_app` olarak korunur. Namespace'in eski
olması normaldir; mağaza kimliği release varyantında uygulanır. İki uygulamanın
yerel verileri ayrıdır. Eski uygulamayı silmeyin; önce çalışma yedeği alın.

## İmzalama

Yerel upload anahtarı `scripts/initialize-upload-key.ps1` ile üretilir. Betik
mevcut anahtar, yapılandırma veya özel klasör varsa durur; anahtar döndürmez,
üzerine yazmaz. Parola kriptografik rastgele üretilir, komut argümanına/çıktıya
yazılmaz. Anahtar RSA 3072 / JKS, alias `kaymakam-upload`.

Birlikte yedeklenecek özel dosyalar:

- `.local/android-signing/kaymakam-upload.jks`
- `apps/kaymakam_app/android/key.properties` (parolaları içerir)

İki dosya Git dışında, erişimleri mevcut Windows kullanıcısı ve SYSTEM ile
sınırlıdır. Aynı bilgisayardaki bu dosyalar bağımsız yedek sayılmaz. Şifreli bir
harici depoya veya güvenilir parola kasasının dosya kasasına kopyalayın. Sohbete,
GitHub'a ya da Play sürüm yükleme alanına bu dosyaları göndermeyin. Anahtarı veya
parolaları kaybederseniz yeni anahtar üretip doğrudan kullanmayın; önce Play'deki
upload anahtarı süreci değerlendirilmelidir. Farklı bilgisayara taşırsanız
`storeFile` mutlak yolunu yeni konuma göre yerelde düzeltin.

## Üretim ve kontrol

Uygulama klasöründe `flutter build appbundle --release --no-pub` çalıştırılır.
Çıktı `build/app/outputs/bundle/release/app-release.aab` olur. İmza denetimi
debug anahtarıyla yayın yapmaya izin vermez ve yapılandırmadaki uygulama kimliğinin
`com.serenaedtech.kaymakam` ile aynı olmasını zorunlu tutar.

Bu ilk test sürümü `0.1.0+1`dir. Play'e aynı sürüm kodu daha önce yüklendiyse
yeniden yüklemeden önce sürüm kodunu artırıp yeniden derleyin.

## Play Console'a yükleme (kullanıcı işlemi)

**17 Ekim kontrol sonucu:** AAB üretildi ancak `flutter build appbundle` komutu
son kontrol aşamasında hata koduyla bitti. `flutter doctor -v`, Android SDK
`cmdline-tools` bileşeninin bulunmadığını ve SDK lisans durumunun bilinmediğini
bildirdi. Kurulu Flutter kaynak kodunda sembol kontrolü `apkanalyzer` gerektirir;
bu araç eksikken genel “failed to strip debug symbols” hatası verilir. Kontrol
atlatılmadı, Flutter SDK kodu değiştirilmedi. Kullanıcı Android Studio SDK Manager
→ SDK Tools → Android SDK Command-line Tools (latest) bileşenini kurup çıkan
lisans koşullarını kendisi incelemelidir. Ardından AAB komutu yeniden çalıştırılıp
başarılı sonucu görülmeden aşağıdaki yükleme adımına geçilmemelidir.

Bağımsız kontroller: 102 test başarılı, Flutter analiz temiz, birleşmiş release
manifestinde doğru paket kimliği / 0.1.0 / kod 1 / target SDK 36 görüldü.
`jarsigner -verify` “jar verified” bildirdi; kendinden imzalı sertifika, zaman
damgası yokluğu ve JDK 25 JarInputStream/manifest sıralaması uyarıları da verdi.
Bu sonuç Play kabulü veya cihaz çalışması olarak yorumlanmadı. AAB içinde tüm
üç mimari için libapp/libflutter `.sym` kayıtları ve imza var; jks/key.properties
yok. İçerik varlığının SHA-256 değeri yayınlı kaynakla birebir eşleşti.

- AAB SHA-256: `6C300BD483895B6F027BAD232DB2198D2EDF47435CDAAD7465F2DF3393989FB8`
- Upload sertifikası SHA-256: `35:6C:D6:38:14:05:80:19:5D:C1:57:24:91:84:74:2F:5D:F7:1A:12:28:2D:B8:8A:E0:D9:CE:01:4C:85:4E:E2`
- Dosya: `apps/kaymakam_app/build/app/outputs/bundle/release/app-release.aab`

Bu hashler yeniden derlemede değişebilir (sertifika aynı kalmalıdır). Anahtarlar
oluşturuldu; harici güvenli yedek kullanıcı tarafından henüz doğrulanmadı.

1. Doğru uygulamayı seçin, **Test edin ve yayınlayın → Test → Dahili test**
   bölümünde yeni sürüm oluşturun.
2. Play App Signing adımını tamamlayın. Yerel anahtarımız upload anahtarıdır;
   kullanıcılara dağıtılan uygulamanın imzasını Play App Signing yönetir.
3. Yalnız `.aab` dosyasını yükleyin. Paket adı ve sürüm kodunu kontrol edin.
4. Not olarak: “İlk dahili test: öğrenme modları, Mozaik Atölye, bölüm denemeleri
   ve yerel ilerleme. Satın alma etkin değildir.” yazabilirsiniz.
5. Test kullanıcılarını ekleyip dahili test dağıtımını başlatın. Katılım
   bağlantısından kurup çevrimdışı açılışı, cevapları, deneme bitişini ve yedeklemeyi
   kontrol edin. Dahili test, zorunlu kapalı testin yerine geçmez.

Bu işlem herkese açık yayın değildir. Ödeme, sunucu doğrulaması ve sınırlı demo
henüz etkin değildir. Gizlilik politikası, mağaza görselleri/beyanları ve kapalı
test gereksinimleri ayrıca tamamlanmalıdır. Bu belge bir mağaza kabul garantisi
veya ödeme sistemi tamamlandı beyanı değildir.

Resmî referanslar: https://docs.flutter.dev/deployment/android ve
https://developer.android.com/studio/publish/app-signing

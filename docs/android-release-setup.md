# Android yayın hazırlığı — 14 Ekim 2026

> 17 Ekim güncellemesi: kullanıcı yayın kimliğini `com.serenaedtech.kaymakam`
> olarak belirledi. Yerel upload imzası ve ilk dahili test işlemleri için
> `android-first-internal-test.md` geçerlidir. Aşağıdaki “kimlik seçilmedi” ve
> “anahtar yok” notları önceki aşamanın tarihsel durumudur.

## Son kod hazırlıkları

- `StartupGate` açılış sırasında yükleme/hata/yeniden deneme ekranını gösterir. Kimlik veya veritabanı hatasında sessiz boş ekran yerine güvenli hata ekranı açılır; hata ayrıntıları kullanıcıya dökülmez. Başarısız başlangıçta açılan veritabanı bağlantısı kapatılır.
- Paket yüklemesi başarısızsa var olan oynanabilir banka ile uyarılı devam edilir. Banka yoksa yeniden deneme ekranı açılır. Eski `ContentSeeder` artık başlangıçta çağrılmaz; demo soru ekleme veya içerik tablosunu temizleme yolu yoktur. Eski seeder dosyası tarihsel olarak durur, çağrılmaz. `SyncScreen` adlı kullanılmayan eski test ekranı main dosyasından kaldırılmıştır.
- Menüde **Uygulama hakkında**: Android paketinden gerçek sürüm/derleme numarası, bağımsız uygulama açıklaması, mevcut çevrimdışı veri akışının teknik bilgilendirmesi ve açık kaynak lisansları. Bu ekran canlı gizlilik politikasının yerine geçmez; hukuki uygunluk veya içerik lisansı onayı değildir.
- Android otomatik bulut yedeği ve cihaz aktarımı açık dışlama kurallarıyla kapatıldı. Eski oturum, kimlik ve veritabanı dosyaları sistem yedeğine bırakılmamalı. Kullanıcı **Verilerim ve yedekleme** ekranından bilinçli dışa aktarım yapar. Bu değişiklik mevcut kayıtları veya geçmişte oluşmuş dış yedekleri silmez. Gerçek cihazda üretici davranışı ayrıca denenmelidir.
- Şifresiz HTTP trafiği manifestte kapatıldı. İleride sunucu bağlantısı HTTPS kullanmalı; bu ayar satın alma doğrulaması sağlamaz.
- `scripts/check-android-release.ps1` bağımlılık → analiz → tüm testler → debug APK sırasını hatada durarak yürütür. `-BuildBundle` verilirse son adım gerçek imzalı AAB olur; kimlik/imza eksikken durur. Anahtar yaratmaz, veri silmez veya mağazaya yüklemez. Varsayılan Flutter yolu parametreyle değiştirilebilir. PowerShell çalıştırma politikası engellerse sistem politikasını değiştirmek yerine belgedeki Flutter komutları tek tek çalıştırılabilir.

Doğrulama: beş yeni açılış/bilgilendirme testi geçti; Flutter analiz temiz; debug APK üretildi. AAPT ile çıkan APK içinde `allowBackup=false`, iki yedekleme XML referansı ve `usesCleartextTraffic=false` doğrulandı. Otomasyon betiğinin PowerShell sözdizimi doğrulandı; adımları ayrı çalıştırıldı. Gerçek imzalı AAB ve cihaz testleri bu aşamada yapılmadı.

Android yedekleme referansı: https://developer.android.com/identity/data/autobackup

Denemeler artık çalışıyor; önceki bölümlerdeki deneme bekleme notları tarihsel kalmıştır. Güncel durum `mock-exams-and-pricing.md` belgesinde. Paket kararı 499 TL tek seferlik Tam Erişimdir; satış ve demo sınırları hâlâ etkin değildir.

İçerik v3 yayını tamamlandı: 3.321 aktif kayıt. Soru üretimi kapalıdır.
Bu belge mağazaya yükleme yapıldığı veya uygulamanın yayına hazır olduğu anlamına gelmez.

## Android imza yapılandırması

Release derlemeleri artık debug anahtarı kullanmaz. `android/key.properties.example`
dosyasını aynı dizinde `key.properties` adıyla yerelde kopyalayın. Kalıcı mağaza
kimliğini `applicationId`, kendi upload keystore yolunu `storeFile`, diğer imza
alanlarını gerçek değerlerle doldurun. Windows dosya yolunda `/` kullanın.
Gerçek dosya ve anahtar Git dışında tutulur; şifreleri sohbet veya dokümana yazmayın.

Kalıcı uygulama kimliği henüz seçilmedi. Mevcut geliştirme kurulumu
`com.example.kaymakam_app` kimliğini korur. Release kimliği ayrı yapılandırılır;
farklı kimlikle kurulan uygulama ayrı bir uygulamadır, debug kurulumundaki çalışma
verileri otomatik taşınmaz. Eski kurulumu silmeyin. Kod namespace'i mağaza kimliği
değildir ve değiştirilmesi gerekmez.

`apps/kaymakam_app/android` içinde önce `./gradlew.bat :app:validatePublishing`
çalıştırılabilir. Eksik kimlik veya anahtar varsa release derlemesi açıklayıcı
hata ile durur. Bu kontrol debug geliştirmeyi engellemez.
Doğru bilgiler tamamlandıktan sonra uygulama dizininden `flutter build appbundle --release`
çalıştırılır. Gerçek imzanın doğruluğunu ayrıca Gradle signing görevi doğrular.

Resmî referanslar: [Flutter Android yayını](https://docs.flutter.dev/deployment/android),
[Android imzalama](https://developer.android.com/studio/publish/app-signing).

## Kod incelemesinde kalan somut işler

- Çevrimdışı başlangıç tamamlandı: `lib/main.dart` Supabase başlatmaz ve anonim
  ağ girişi yapmaz. `LearnerIdentity`, önce sabit yerel kimliği, ilk geçişte ise
  eski `sb-10-auth-token` oturumunun kullanıcı kimliğini kullanır. Süresi dolmuş
  oturum da yerel kayıt sahibini korur; token kullanılmaz. Eski oturum ve veritabanı
  kayıtları silinmez veya başka kullanıcıya taşınmaz. Oturum yoksa/bozuksa önceki
  çevrimdışı kimlik `local_user` kullanılır. Silinmiş oturumdan eski kullanıcı
  kimliği kurtarma ve farklı uygulama kimlikleri arasında taşıma bu kapsamda değildir.
- `SyncService` varsayılan olarak çevrimdışıdır; içerik indirme ve olay gönderme
  ağ isteği yapmaz, bekleyen olaylar korunur. Yerel test adresi/anahtarı kaldırıldı.
  Gelecek canlı servis açık yapılandırma ve ayrı hesap geçişi tasarımı gerektirir.
- Gerçek mağaza satın alımı/abonelik entegrasyonu yok. Ürünler, fiyatlar, satın alma
  geri yükleme ve yetki doğrulama tamamlanmadan ücretli kullanım vaat edilmemeli.
- Gizlilik metni ve mağaza beyanları gerçek veri akışı belirlendikten sonra
  hazırlanmalı; bu çalışma hukuki beyan veya içerik hakkı onayı sağlamaz.
- Android kalıcı kimliği, upload anahtarı ve geliştirici hesabı; iOS bundle ID,
  Apple hesabı, Mac/Xcode imzalı derleme ve cihaz testleri tamamlanmalı.
- Deneme konu dağılımı onayı, uygulama simgesi, ekran görüntüleri ve gerçek cihazda
  çevrimdışı ilk açılış/güncelleme/ilerleme kabul testi henüz tamamlanmış sayılmaz.

Önerilen devam: gerçek cihazda çevrimdışı güncelleme kabul testi,
ardından ödeme kararı ve mağaza kimliklerinin kesinleştirilmesi. Yeni soru üretimi yok.

## Bu çalışmadaki doğrulama

Gradle Kotlin yapılandırması (`:app:tasks --all`) başarılı. Yayın anahtarı olmadan
`:app:preDebugBuild :app:writeDebugApplicationId` başarılı. `:app:validatePublishing`
kalıcı kimlik verilmediğinde beklenen açıklayıcı hata ile durdu. Gerçek upload
anahtarıyla release imzalama, tam APK/AAB üretimi ve iOS derlemesi yapılmadı.
Flutter analizinde tespit edilen eski Supabase `anonKey` parametresi, kurulu
SDK'nın eşdeğer `publishableKey` parametresine geçirildi; anahtar değeri değişmedi.

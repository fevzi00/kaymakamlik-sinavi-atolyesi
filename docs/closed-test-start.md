# Kaymakam kapalı testi — 17 Ekim 2026

> Güncel Supabase durumu: Kullanıcı CLI girişini tamamladı; ödeme şeması ve
> doğrulama işlevi kuruldu. Ayrıntı: [play-backend-deployed.md](play-backend-deployed.md).
> Aşağıdaki CLI oturumu bekleniyor notu kurulum öncesi kayıttır. Kullanıcı
> kapalı test için katılımcı arıyor; henüz katılım sayısı/tarihi doğrulanmadı.

Kullanıcı kapalı test şartına tabi olduğunu doğruladı. Üretim erişimi için
en az 12 test kullanıcısının son 14 gün boyunca kesintisiz katılımı ve ardından
üretim erişimi başvurusu gerekiyor. Dahili test bu süreye sayılmaz. E-posta
listesine eklemek tek başına katılım değildir; kullanıcı doğru Play hesabıyla
katılım bağlantısını açıp teste katılmalıdır.

## Başlangıç yolu

1. Play Console → Kaymakam → Test edin ve yayınlayın → Test → Kapalı test.
2. Mevcut kanalı yönetin veya bir kapalı test kanalı oluşturun.
3. Ülkeler/bölgeler: yalnız Türkiye. Ülke Play hesabı ülkesidir.
4. Test kullanıcıları: e-posta listesine gerçek test kullanıcılarını ekleyin,
   listeyi kanala seçip kaydedin. Katılımcı sayısının düşmesine karşı 15–20 kişi
   bulmak yararlı olabilir; resmî minimum 12'dir.
5. Sürüm oluşturun. İlk aşamada Play'e yüklenmiş `0.1.1` / kod `2` paketini
   kitaplıktan ekleyebilir veya dahili sürümdeki **Sürümü tanıt / Promote release**
   seçeneği sunuluyorsa kapalı test kanalına ilerletebilirsiniz. Aynı AAB'yi
   yeni paket gibi tekrar yüklemeyin. Yeni derleme yüklenirse kod en az 3 olmalı.
6. Bu sürümün mevcut özelliklerini doğru açıklayın: konu çalışmaları, Mozaik,
   denemeler, çevrimdışı ilerleme ve yedekleme. Satın alma henüz etkin değil.
7. Kontrol panelinde kapalı test için istenen mağaza ve uygulama içeriği
   görevlerini tamamlayın. Google'ın gösterdiği eksik görevleri çözmeden test
   dağıtımı açılmayabilir. Üretime yayın göndermeyin; hedef kapalı testtir.
8. Sürümü incelemeye/kapalı teste gönderin. Onay/dağıtım sonrası Test kullanıcıları
   sekmesindeki katılım bağlantısını **kendiniz** paylaşın. Davetler gönderilmedi.
9. Kullanıcılar bağlantıda teste katılıp Play'den kurmalı. Konsoldaki katılım
   sayısını ve üretim erişimi şartlarını izleyin. Başlangıç tarihi henüz bilinmiyor;
   bugün 14 günlük sürenin başladığı veya tamamlanacağı tarih varsayılmaz.

Dahili testte olan bir hesap kapalı test için önce dahili testten çıkmalıdır;
sonra kapalı test bağlantısına katılmalıdır. Uygulamayı silmek yerine Play
güncellemesini kullanın; silmeden önce çalışma yedeği alın.

## Test sırasında

Temaları, altı öğrenme modunu, farklı dersleri, Mozaik ve günlük görevi, deneme
tamamlamayı, işaretleri, çevrimdışı yeniden açılışı ve yedek geri yüklemeyi
deneyin. Tarih, telefon modeli, uygulama sürümü, yapılan işlem, beklenen/gerçek
sonuç ve düzeltilen sürüm bilgileriyle geri bildirim kaydı tutun. Hassas veri veya
satın alma tokenı istemeyin. Geri bildirim özeti üretim erişimi başvurusunda gerekir.

Bu sırada test kanalına düzeltme/güncelleme dağıtılabilir; testçileri kanaldan
çıkarmayın. Son sürümde ödeme de test edilmeli. Play **lisans testi** ayrı bir
ayardır; kapalı teste katılım gerçek ödeme yapılmayacağını garanti etmez. Mevcut
pakette satın alma başlatılamaz. Ödeme etkin bir pakete geçmeden ilgili hesaplar
lisans testine de tanımlanmalı.

Google 14 günlük şart sağlandıktan sonra otomatik üretim yayını yapmaz. Üretim
erişimine başvurulur, gerçek test/geri bildirimler açıklanır; değerlendirme ve
sonrasında üretim sürüm incelemesi ayrıca gerekir.

Kaynaklar:
- https://support.google.com/googleplay/android-developer/answer/14151465?hl=tr
- https://support.google.com/googleplay/android-developer/answer/9845334?hl=tr

## Supabase kurulumu ile paralel ilerleme

> Güncelleme: CLI girişi ve hesapsız ödeme sunucusu kurulumu tamamlandı.
> Aşağıdaki ilk kurulum notları tarihsel kayıttır; güncel durum ve kalan
> lisans testi: [accountless-purchases.md](accountless-purchases.md).

Kullanıcı `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` secret'ını Supabase'e eklediğini
bildirdi. Yerel CLI (`2.119.0`) proje listelemede **Access token not provided**
döndürdü. Tarayıcıdaki Supabase oturumu CLI oturumu sağlamaz.

Kullanıcının kendi terminalinde `supabase.cmd login` yapması gerekiyor. Şifre,
access token veya doğrulama kodu sohbete istenmez. Ardından çalışma klasöründe:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\setup-play-backend.ps1
```

Betik yalnız `hblatgplacvdaaokxiwr` projesini hedefler, proje erişimini ve Google
secret'ının **adını** kontrol eder. İki ödeme migration'ını tek atomik ve tekrar
çalıştırılabilir SQL kurulumunda uygular; yalnız `verify-play-purchase` işlevini
API üzerinden dağıtır. `db push`, reset/seed, eski `build-release` dağıtımı yoktur.
Secret değeri okunmaz, test/gerçek ödeme açılmaz. Kurulum sonrası kimliksiz HTTP
isteğinin reddedildiği kontrol edilir. Bu kontrol Google yetkilerini veya gerçek
ödeme akışını test ettiği anlamına gelmez.

Yerel hazırlık: `scripts/setup-play-backend.ps1 -PrepareOnly`. SQL
`.local/play-backend/install.sql` olarak oluşturulur. Üç yeni PostgreSQL testi
tekrar kurulumda kayıtların korunduğunu, tanınmayan mevcut nesnelerde durduğunu
ve izin/sürüm sapmalarında değişiklik yapmadığını doğruladı. Toplam 9 SQL testi
başarılı; PowerShell sözdizimi ve PrepareOnly çalışması başarılı.

Uzak kurulum henüz çalıştırılmadı. CLI oturumu açılınca devam edilecek.

# Resmî kaynak bağlantıları — 20 Ekim 2026

## Gerekçe

Play Console, kapalı test Alpha gönderimindeki 9 (0.1.8) sürümünü ve mağaza girişini “Yanıltıcı İddialar / Resmi Bilgilerle İlgili Kaynak Bağlantısı Eksik” gerekçesiyle reddetti. Bu kayıt, soruların yanlış bulunduğu veya hesabın askıya alındığı anlamına gelmez. Google, resmî bilgiler için erişilebilir bağlantılar ve açık bağımsızlık beyanı istedi.

## Düzeltme

- 0.1.9+10: ana menü → **Resmî kaynaklar**; ayrıca Uygulama hakkında ekranının üst kısmında düğme. Ücretsizdir, hesaba veya Premium'a bağlı değildir.
- Öğrenme, Mozaik ve deneme ekranlarının üstündeki kaynak simgesi aynı sayfayı açar; sorunun mevcut kaynak adı, dayanak bilgisi ve varsa doğrudan bağlantısı ayrıca görünür. Oturum ve cevap durumu değişmez.
- On resmî kaynak: ÖSYM, AYM Anayasa, UYAP mevzuat/içtihat, TÜİK, TCMB, SBB kalkınma planları, MSB Millî Mücadele, AİHM Türkçe sözleşme, TİHEK, KVKK. Mağaza tam açıklamasında da aynı URL'ler ve en başta bağımsızlık beyanı bulunur.
- Bağlantılar `url_launcher` ile dış tarayıcıda açılır. Açılamazsa hata mesajı ve kopyalama seçeneği vardır. Kaynak kaydından yalnız izin verilen kurumsal/eğitsel alan adlarındaki HTTPS bağlantıları alınır; yerel PDF yolu, kullanıcı bilgisi, özel şema ve farklı port açılmaz.
- Kaynak rehberi bir genel yönlendirmedir; doğrudan bağlantısı olmayan sorulara uydurma kaynak atanmamıştır. Bu sorularda bu sınırlama açıkça belirtilir. Bu çalışma tüm bankanın güncellik/doğruluk denetimi veya tüm mevcut URL'lerin çalıştığı garantisi değildir.
- Yeni soru, kart veya varyant üretilmedi. Banka SHA-256 değişmedi: `FA0CF788CA0B9E3F29113CC36A4729231780FD534F68EC9F98B85A721F8BB300`.

## Kontroller

Flutter analizi hatasız; 154 test geçti, isteğe bağlı iki test atlandı. Yeni testler kurumsal URL süzme, bankadaki HTTPS kaynakların erişim yolunun korunması, mağaza metni–rehber tutarlılığı / 4000 karakter sınırı, ücretsiz erişim, tarayıcı hatası/kopyalama ve sorudan kaynak ekranına dönüşüm yolunu kapsar.

Ek olarak kaynak rehberi üç temada ve %150 yazı boyutunda sınandı; beş kaynak testi geçti ve son kod analizi hatasız tamamlandı. Görsel kanıtlar `.local/store/proofs/sources-*.png` altında; inceleme için gerçek Flutter widget çıktılarıdır.

On kaynak URL'si web üzerinden açılarak kontrol edildi. AYM'nin `www` olmayan Anayasa adresi kullanıldı; Mevzuat Bilgi Sistemi ve ATAM ana sayfaları araştırma aracında zaman aşımına uğradığı için genel rehberde bunların yerine açılabilen ilgili UYAP ve MSB adresleri seçildi. Soru kayıtlarının tarihsel kaynakları değiştirilmedi.

## Console / yayın sınırı

Yeni yapay zekâ öğe beyanında kullanıcı, etiketleme seçeneğiyle ilerlemeyi açıkça onayladı. Gerçek uygulama ekranları ve kodla hazırlanmış simge/grafik AI destekli hazırlanmış öğeler olarak seçildi. Görsellerin gerçek uygulama ekranı olması değişmedi.

Mağaza açıklaması ve görsel beyanı Console'da kaydedildi; “Değişiklik kaydedildi. Yayınlama özeti sayfasından incelemeye gönderin.” mesajı görüldü.

İmzalı test AAB hazır: **0.1.9+10**, SHA-256 `41FC8865B22F94BC46EA4552B49D7EC339999DB6FB018A604ECB2FD964FE7A21`. `build-play-license-test.ps1` ile paket/sürüm, önceki upload sertifikası, imza, HTTPS/Billing izinleri ve AAB içindeki onaylı banka özeti doğrulandı.

Paket hazırlama, Console kaydı ve Google inceleme onayı ayrı adımlardır. Bu belge tek başına gönderim veya yayın onayı değildir. Mevcut test ödeme ayarları ve inceleme erişim hash'i korunur; canlı satış modu açılmaz. Yeniden gönderimin son durumu ayrıca doğrulanmalıdır.

## 20 Ekim tur sonu: gönderim onayı bekleniyordu

10 (0.1.9) AAB Play Console tarafından kabul edildi, Alpha sürümüne kaydedildi; önceki 9 paketi yeni sürüme dahil edilmedi. Desteklenen cihaz kaybı bildirilmedi.

Yayın özeti, reddedilen ilk gönderimin **13 değişikliğini** birlikte yeniden gönderiyor: yeni Alpha paketi, Türkiye dağıtımı/kanal/testçi listesi, mağaza girişi, önceki içerik sınıflandırması/hedef kitle/gizlilik/reklam/veri güvenliği/sağlık/kategori kayıtları. Bu turda bu eski beyanların içeriği değiştirilmedi.

Son “Değişikliği incelemeye gönder” işlemi, yalnız kaynak düzeltmesi değil bu toplu kapsam için açık kullanıcı onayı gerektiği gerekçesiyle güvenlik kontrolünde durduruldu. **Google'a yeniden inceleme gönderimi henüz tamamlanmadı.** Kullanıcıya 13 değişikliğin birlikte gönderilmesi için kapsamı belirten onay sorulmalı; onaydan sonra mevcut Console onay penceresinden devam edilmeli. Paket tekrar üretilmek veya yüklenmek zorunda değil. Kanıt: `.local/store/proofs/resubmission-confirmation-2026-10-20.png`.

## 21 Ekim 2026: toplu gönderim tamamlandı

Kullanıcı 13 değişikliğin birlikte yeniden incelemeye gönderilmesini açıkça onayladı. Yayın özetinde aynı kapsam ve 10 (0.1.9) paketi doğrulandı; son onay düğmesiyle gönderim tamamlandı. Console artık **İncelenmekte olan değişiklikler** altında 10 (0.1.9) gösteriyor; hızlı ön kontrollerin devam ettiği ve başarıyla tamamlanınca incelemeye aktarılacağı belirtiliyor. Bu, Google politika onayı veya dağıtımın başlaması değildir. Yönetilen yayınlama etkin bırakıldı; yayınlama düğmesine basılmadı. Kanıt: `.local/store/proofs/resubmitted-2026-10-21.png`.

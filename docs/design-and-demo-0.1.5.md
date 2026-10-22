# Kaymakamlık Sınavı Atölyesi — tasarım ve demo kararı

> Tarihsel sürüm notu. Ücretsiz kapsam ve canlı tema, kullanıcının sonraki
> talebiyle [0.1.6 kararları](design-and-free-workshops-0.1.6.md) ile güncellendi.
> Aşağıdaki 40 soru ve ücretli günlük Mozaik tanımı artık geçerli değildir.

18 Ekim 2026. Kullanıcının son tasarım notları ve demo kapsamı, 0.1.4'teki
ders/mod başına 30 soru ve ücretsiz Mozaik örneği kararının yerine geçer.
Soru üretimi kapalıdır. İçerik paketi, soru ID'leri, kullanıcı onayları ve yerel
çalışma geçmişi değiştirilmedi. Hiçbir sunucu ayarı veya mağaza ürünü değiştirilmedi.

## Görünüm

- Uygulama adı: **Kaymakamlık Sınavı Atölyesi**. Ana başlık, hakkında/lisans
  ekranı, Android uygulama etiketi ve iOS görüntü adı aynı ismi kullanır.
- Mozaik Atölye ve Deneme atölyesi ana ekranda hemen alt alta, kompakt kartlar.
- Tarih yanındaki BUGÜN ve “Bugünün sayfasını birlikte açalım.” kaldırıldı.
- Konu kapsamı, günlük hedef ve oturum ilerlemesi yüzde ve ince çizgiyle gösterilir.
  Bu oran başarı tahmini değil, çalışma kapsamı/oturum tamamlanma oranıdır.
- Çalışma merkezinde Tekrar/Kaydedilenler, tek konu filtresi, arama ve sabit
  çalışma düğmesi; önceki işaretleme ve seçilen sorularla çalışma korunur.
- İlerlemem'de normal Mozaik ve Günlük Mozaik toplam puanları ayrı, her birinin
  tarihli son çalışması ve puan geçmişine bağlantısı vardır. Mevcut kayıtlar okunur;
  puanlar yeniden yazılmaz. Güncellemeler veri değiştikçe ekrana yansır.
- Cevap açıklamasının altına otomatik eklenen konu/alt konu/paket metaverisi
  kaldırıldı. Cevap ve öğretici açıklama korunur; kaynak ve paket kayıtları
  veri tabanında, yedeklerde ve içerik yönetiminde saklanmaya devam eder.

## Yeni ücretsiz kapsam

Yalnız iki dersin **her modunda ayrı ayrı %5**. Soru sayıları tam sayıya aşağı
yuvarlanır (`havuz ~/ 20`); limitin üzerinde ek soru açılmaz. Bozuk/oynanamayan
kayıtlar seçime girmez. Aynı içerik paketinde seçki sabittir; tekrar giriş,
yanlışlar, işaretliler veya kayıtlı oturumlar yeni bir ücretsiz havuz üretmez.

| Ders | Çoktan seçmeli | Doğru/yanlış | Boşluk | Kart | Önce Hatırla | Pusula | Toplam |
|---|---:|---:|---:|---:|---:|---:|---:|
| Anayasa Hukuku | 9 | 3 | 3 | 3 | 3 | 3 | 24 |
| Atatürk İlkeleri ve İnkılap Tarihi | 5 | 2 | 2 | 2 | 3 | 2 | 16 |

Toplam **40 farklı mevcut soru ID'si**. Diğer altı ders kilitli. Seçimde mevcut
açıklama/kaynak doluluğu ve alt konu çeşitliliği ölçütleri korunur; bu puanlama
yeniden uzman incelemesi veya bütün soruların doğruluğu garantisi değildir.

Mozaik (günlük dahil) ve bölüm denemeleri Premium kapsamındadır. %5 havuzu,
Mozaik'in 6+6+6+2 dağılımını karşılamaz; eski 20 soruluk ücretsiz örnek kaldırıldı.
20 soruluk asıl atölye, puan ve seri kuralları değiştirilmedi. Eski puanlar ve
çalışma geçmişi okunabilir; yeni oturum başlangıçları güncel erişimle doğrulanır.

Konu listesi kilitli dersleri gizlemez: kilit + Premium etiketi gösterir. Açık iki
derste %5 önizleme ve “Tüm soruları aç” bulunur. Kilide dokunmak kapatılabilir
bir avantaj ekranı açar; “Premium’u incele” mevcut Tam Erişim sayfasına gider.
Uygulama hesabı veya abonelik eklenmedi. Tek seferlik ürün aynı:
`ksatolye_full_access`, Android paket kimliği `com.serenaedtech.kaymakam`.

## Araştırma ve reklam ifadesi

- [Babbel](https://support.babbel.com/hc/en-us/articles/205600498-Try-Babbel-for-free):
  ücretsiz örnek dersler, tüm kursa erişim için ücretli paket yaklaşımı.
- [Busuu](https://help.busuu.com/hc/en-gb/articles/16269241908497-What-is-Premium):
  ücretsiz ve Premium olanakların ayrımı.
- [Duolingo](https://blog.duolingo.com/copy-testing-experiments/):
  ücretli faydaları kullanıcıya anlaşılır ifadelerle açıklama.

Bunlar doğrudan kopyalanan ekranlar değil, resmi kaynaklardaki ürün yaklaşımlarıdır.
Kilit, Premium etiketi ve kapatılabilir avantaj ekranı bu uygulamanın tasarımına
uyarlanmıştır. Premium'da **Reklamsız çalışma** belirtilir. Uygulamada henüz
reklam SDK'sı/gösterimi bulunmadığından mevcut test sürümünün ücretsiz kullanımında
da reklam gösterilmediği açıkça yazılır. Reklam entegrasyonu bu çalışmada yapılmadı.

## Doğrulama ve test paketi

Hazırlanan test sürümü: **0.1.5+6**. Seçim ve oynanabilir 40 ID gerçek onaylı içerikten test
edilir. Kilitli ders, normal/günlük Mozaik ve doğrudan deneme rotaları; satın
alma doğrulamasıyla açılma ve doğrulama kaldırıldığında yeniden kilitlenme kontrol
edilir. Puan ayrımı, kullanıcı izolasyonu ve canlı güncelleme test edilir.
320 piksel genişlik ve %150 yazıyla üç tema kontrol edilir. Görseller:
`apps/kaymakam_app/build/design-review/` (test ortamı önizlemeleri).

`flutter analyze --no-pub` temiz; **134 Flutter testi başarılı**. Değişen ekran
metinlerine bağlı eski testler güncellendi. Yeni testler %5 sınırı, Premium'a
geçiş/erişim kaybı, günlük ve normal atölye kilitleri, puanların ayrı ve kullanıcıya
özel tutulması ile üç temada küçük ekranı kapsar. Paket/kaynak metaverisinin
yanıt metnine eklenmediği de doğrulandı. Sunucu testleri bu çalışmada tekrar
çalıştırılmadı; sunucu kodu değiştirilmedi.

İmzalı test paketi yolu: `apps/kaymakam_app/build/app/outputs/bundle/release/app-release.aab`.
`scripts/build-play-license-test.ps1` analiz, tüm Flutter testleri, imza/paket
kimliği, izinler ve içerik bütünlüğünü denetler. Mağazaya otomatik yükleme yapmaz.

Derleme ve imza kontrolü başarılı; AAB **61.835.721 bayt**. SHA-256:
`F2F3EB57214FFE9A042E3F904F5445B4FA451CA73D80C94AB7F1B34E712A16D7`.
Önceki upload sertifikası ve paket kimliği eşleşti; BILLING/INTERNET/HTTPS
kontrolleri geçti. Onaylı içerik özeti değişmedi:
`FA0CF788CA0B9E3F29113CC36A4729231780FD534F68EC9F98B85A721F8BB300`.
Jarsigner exit 0; önceki derlemelerdeki JDK sertifika/zaman damgası/JarInputStream
uyarıları devam eder. Önceki AAB `.local/play-test-builds/` altında korunur.
Play Console'a yükleme veya cihazda bu sürümün kurulumu bu çalışmada yapılmadı.

Ödeme altyapısı hâlâ **yalnız Google Play lisans testi** içindir. Gerçek para ile
satış açılmadı. 24 saatlik bellek doğrulaması, başlangıçta çevrimiçi geri yükleme,
kalıcı çevrimdışı lisans/iade bildirimleri ve mağaza yayın hazırlığına ilişkin
önceki teknik sınırlar devam eder. Yeni sürümün fiziksel cihaz kabulü ayrıca yapılır.

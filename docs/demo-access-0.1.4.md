# 30 soruluk demo ve Tam Erişim — 18 Ekim 2026

> Tarihsel sürüm kaydıdır. Kullanıcı bu kararı aynı gün değiştirdi: yalnız Anayasa
> Hukuku ve Atatürk İlkeleri ve İnkılap Tarihi'nde her modun %5'i ücretsiz.
> **Güncel karar ve uygulama: [Tasarım ve demo 0.1.5](design-and-demo-0.1.5.md).**
> Aşağıdaki 30 soru ve ücretsiz Mozaik örneği kuralları artık uygulanmaz.

Kullanıcı 6 soruluk öneriyi değiştirdi: **her derste her mod için en az 30**
soruluk kaliteli bir demo istedi. Güncel karar budur. Soru üretimi kapalıdır;
hiçbir yeni soru veya varyant üretilmedi, onaylı kütüphane değiştirilmedi.
Kullanıcı 0.1.3 sürümünde satın alma sonrası geri yüklemenin de doğrulama
gösterdiğini bildirdi. Bu cihaz bildirimi kayıtlıdır; iade/bekleme testinin yerine geçmez.

## Ücretsiz kapsam

- 8 ders × 6 öğrenme modu × 30 mevcut onaylı soru = **1.440 farklı seçilmiş ID**.
  Gerçek mobil paket engine üzerinden doğrulandı; 48 havuzun hepsinde 30 var.
- Havuzlar her açışta aynı kalır; yeni/yanlışlar/tekrar/işaretliler bu ID setinden
  seçilir. Geçmiş kayıtları silme veya kullanıcı düzeltmelerini değiştirme yoktur.
- Seçim önce açıklama yeterliliği, kaynak başlığı/konumu/referansı ve öğrenme
  hedefi doluluğunu puanlar; eşit puanda alt konu çeşitliliğini gözetir. Kalite
  puanı **hukuki doğruluk veya yeni uzman onayı değildir**. Kullanıcının daha
  önce onayladığı içeriklerin metadata ölçütleriyle seçkisidir. Aynı ID aynı
  içeriktir; yeni kimlikle çoğaltma yoktur.
- Bir Mozaik örneği: Anayasa Hukuku / Temel, aynı 20 soru, 6+6+6+2 dağılımı.
  Ücretsiz günlük görev de bu sabit örneği kullanır; rastgele bütün bankayı açmaz.
  Bu örneğin ID'leri tekrar/işaretli çalışma için ayrıca izinlidir. Bu nedenle
  Anayasa'da seçkinin dışında örneğe ait küçük ek havuz olabilir; 30 alt sınırdır.
- Deneme geçmişi ve kişisel puanlar korunur; yeni bölüm denemeleri ve diğer
  atölyeler Tam Erişim gerektirir. Tam Erişim tüm mevcut bankayı kullanır.

## Erişim ve test sınırları

`MembershipRuntime` doğrulanmış Play sonucunu erişime bağlar. Ürün kimliği
`ksatolye_full_access`, paket adı `com.serenaedtech.kaymakam`. Kullanıcı hesabı,
e-posta/şifre veya anonim Supabase Auth yoktur. Yerel çalışma kimliği değişmez.

Bu sürümde doğrulanmış erişim **yalnız uygulama belleğinde**, en çok 24 saat
geçerlidir. Açılış/resume sırasında Play sahipliği sunucuda yeniden sorgulanır.
Başarılı boş geri yükleme erişimi kapatır. Ağ hatası süreyi uzatmaz; mevcut
bellek doğrulaması bitene kadar korunur. Saatin geriye alınması da süre kontrolünü
geçmez. Tamamen kapatıp yeniden açınca internetle yeniden doğrulama gerekir.
Satın alma hakkı yerel yedeğe veya güvensiz bir premium=true tercihe yazılmaz.
**Kalıcı imzalı çevrimdışı lisans henüz yoktur; bu test davranışı üretim için
tamamlanmış çevrimdışı ödeme deneyimi diye sunulmamalıdır.**

Oturum açma noktaları, doğrudan çalışma/deneme ekranları, kişisel soru seçimi,
kaydedilmiş çalışma açma ve atölye başlangıcında kontrol vardır. Doğrulanmış
erişim kalkınca ücretli oturum ekranı kilitlenir; çalışma kayıtları silinmez.
İçerik dosyası pakette bulunduğu için değiştirilmiş istemciye karşı DRM iddiası yoktur.

Test paketinde **Tam Erişim → Demoyu önizle · test** anahtarı, satın alımı silmeden
ücretsiz görünümü denemeye yarar. Kapatmak tek başına hak vermez; doğrulanmış
satın alım gerekir. Anahtar ve erişim bellektedir, hesap veya ödeme oluşturmaz.

Sürüm **0.1.4+5**, `DEMO_ACCESS_ENABLED=true` ile hazırlanır. Normal release
varsayılanı da demo ile sınırlıdır; test/debug eski davranışı korur. Canlı satın
alma gateway'i henüz açık değildir. `PLAY_BILLING_TEST_MODE=true` paket ve sunucu
yalnız lisans testi içindir; gerçek para makbuzları reddedilir. Son AAB'yi kullanıcı
test kanalına yükleyecek; otomatik mağaza yayını yapılmadı.

## Doğrulanmış paket

`flutter analyze --no-pub` temiz, **130 Flutter testi başarılı**. Mevcut onaylı
bankada 48 grubun her birinde 30 seçilmiş oynanabilir soru ve toplam 1.440 ID
doğrulandı. Beş yeni test; deterministik kalite/konu seçimi, gerçek banka
sayımı, sabit Mozaik örneği, hak süresi/geri alma, demo önizleme anahtarının hak
vermemesi ve doğrudan rota korumasını kapsar. Sunucu kodu/şeması/secrets bu
çalışmada değiştirilmedi; önceki Node/SQL testleri yeni bir çalıştırma gibi sayılmadı.

İmzalı AAB:
`apps/kaymakam_app/build/app/outputs/bundle/release/app-release.aab`.
Sürüm **0.1.4**, kod **5**, SHA-256:
`E9D01E20D045F9FA85F32C0C56AE6BFF844BFE73D362199E59BA54059EED12E5`.
Paket kimliği ve önceki upload sertifikası eşleşti; internet/BILLING/HTTPS
ayarları, paket içindeki onaylı içerik ve gizli dosya adı kontrolleri geçti.
İçerik SHA-256 değişmedi:
`FA0CF788CA0B9E3F29113CC36A4729231780FD534F68EC9F98B85A721F8BB300`.
Jarsigner exit 0; önceki paketlerdeki JDK kendinden imzalı sertifika/zaman
damgası/JarInputStream uyarıları mevcut. Eski paketler yerelde korunur.

Kullanıcı mevcut test kanalında bu AAB'yi yükleyip Play'den güncelleyecek.
Tam Erişim ekranında **Demoyu önizle · test** ile ücretsiz görünümü açabilir;
kapatınca mevcut doğrulanmış satın alımıyla tam erişime döner. Yeni bir satın
alma veya test siparişi iadesi gerekmez. Gerçek para kartıyla test yapılmamalıdır.

## Yayın için kalan gerçek kapılar

1. Bu paketle demo önizleme, 30 soruluk havuz, Mozaik örneği, ücretli deneme
   kapısı ve geri yüklenen tam erişimin cihaz kabulü.
2. Google lisans testinde ret/bekleme, yalnız test siparişinde iade/geri alma,
   ağ kopması ve yeniden kurulum kabulü. Kullanıcıdan token/şifre istenmez;
   test siparişi dahi izinsiz iade edilmez. Mevcut çalışma geçmişi için yedek önerilir.
3. Canlı ödeme kabulünü ayrı incelemeyle açma; güvenilir çevrimdışı erişim,
   iade bildirimleri/reconciliation ve kalıcı teslimat yeniden deneme davranışı.
   Mevcut sunucu hash-only kayıtlarıyla otomatik RTDN/Voided Purchase takibi yoktur.
4. Gerçek veri akışına uygun yayımlanmış gizlilik politikası, destek bilgileri,
   Play veri güvenliği/mağaza beyanları ve kapalı test/üretim erişimi şartları.
   Test katılımcı sayısı/tarihleri bağımsız doğrulanmadı. Kod veya test satın alımı
   bu bekleme/inceleme süreçlerini kendiliğinden tamamlamaz.

Bu belge ve test paketi, "uygulama mağazada yayında" veya "her şey bitti"
iddiası değildir. Yeni soru üretimi bu yapılacaklar arasında değildir.

# Büyük içerik havuzu üretim planı

> 14 Ekim 2026: Kullanıcı son partiden sonra soru üretimini kapattı. Aşağıdaki üretim planı tarihsel belgedir; yeni üretim talimatı değildir. Güncel karar: [Üretim kapanışı](content-production-closure-2026-10-14.md). Mevcut soruların inceleme, düzeltme ve onay/yayın süreçleri devam eder.

## 9 Ekim güncellemesi — kaynak ve kazanım odaklı hedef

Kullanıcı geniş bir içerik havuzu istiyor; küçük pilot ürünün nihai hedefi değil. Ancak önceki sabit 950 etkinlik hedefi ve %40/%35/%25 seviye dağılımı kaldırıldı. Hedefler her çalışma alanının kaynak kapsamı ve kazanımları üzerinden, altı mod × üç seviye için gerekçesiyle belirlenir. Boş hedef planlanmamış, açıkça girilmiş 0 ise o satırda üretim yapılmayacak anlamına gelir. Eski kayıtlar otomatik hedef almaz. Dar konular tekrarlarla şişirilmez; revizyonlar yeni özgün içerik sayılmaz.

Genel bakış ve konu kütüphanesinde ilk kaynak haritası bulunur: 8 ders, 24 çalışma başlığı, “Üretilebilir / Ek kaynak gerekli / Doğrulama bekliyor” durumları. Bu editoryal ayrıştırma resmî ayrıntılı müfredat değildir. “Üretilebilir” yalnız belirtilen kaynak kapsamından taslak hazırlanabileceğini belirtir; yayın onayı değildir. Ayrıntılar: [Kaynak yol haritası](source-roadmap.md).

İçerik Atölyesi → Kaynak & üretim içinde üretim planı eklendi. Plan şu anda seçili alt konu çalışma alanını kapsar; ders genelini toplamaz.

- Altı mod ve üç seviye için hedef, tekil mevcut, onaylı, teknik kontrolleri geçen ve üretilecek sayıları ayrı gösterir. Seviyesi eksik eski kayıtlar ayrı görünür.
- Önce Hatırla için kart biçiminde, Karar Pusulası için çoktan seçmeli biçimde ayrı özgün taslaklar üretilebilir. `productionMode` hangi kotaya ait olduğunu belirtir. Etiketsiz eski kayıtlar temel biçimlerine sayılır; otomatik olarak iki kez sayılmaz.
- Kaynak bilgilerini, kazanımları, hedef gerekçesini ve gerekli mod/seviye hedeflerini doldur; satırdan en fazla 25 içeriklik parti talimatı oluştur, ücretsiz AI aracına elle aktar, JSON yanıtını aynı partiye yapıştır.
- `learningObjective`, `sourceReference`, `productionMode`, `difficulty` korunur. Yanlış mod/seviye, eksik alan, yinelenen seçenek, birebir tekrar ve fazla içerik partinin tamamını reddeder; kısmi yazma olmaz. Daha küçük geçerli parti kabul edilir.
- Yanıtlar daima taslak olarak eklenir; mevcut özet, kavramlar ve sorular korunur. Alanlar yerel kayıt ve yedeklerde saklanır. Kaynak veya çalışma alanı değişince eski hazırlanmış talimatla içe aktarım durur.
- Teknik kontrol kaynak doğruluğunu ve anlamsal benzerliği doğrulamaz. Onaylı sayısı yayınlanmış sayısı değildir.
- 12 Ekim'de ilk yerel, sürümlü mobil aktarım hattı ve modlara özel havuz filtrelemesi eklendi. **Mobil aktarım** ekranı yalnız seçilmiş onaylıları JSON'a dönüştürür; mobilde önizleme ve açık yükleme gerekir. Bulut / Store yayını değildir. [Kullanım rehberi](mobile-content-publication.md). Planlanan, taslak, onaylı ve cihaza yüklenmiş sayıları birbirinden ayrıdır.

Bu belge üretim önerisidir; soru onayı, yayın veya doğruluk kontrolünün tamamlandığı anlamına gelmez.

## Tarihsel küçük pilot önerisi (nihai ürün hedefi değildir)

Anayasa Hukuku / temel ilkeler: mevcut 25 soruluk yayınlanmamış pilotu kaynakla yeniden karşılaştır. Uygun olanları koru; kaynak kontrol tarihi boş veya cevabı belirsiz olanı yayınlama. Önerilen ilk hedef 36 onaylı içerik: üç seviyenin her birinde 3 çoktan seçmeli, 3 doğru/yanlış, 3 seçenekli boşluk ve 3 bilgi kartı. Bu hedefe ulaşmak için mevcut sorular silinmez veya sırf kotayı doldurmak için zor olarak etiketlenmez. Kaynak yeterli değilse kapsam genişletilmeden önce eksikler raporlanır.

Altı mod dört içerik türünden beslenir: Önce Hatırla kart/boşluk içeriklerini, Karar Pusulası çoktan seçmeli soruları kullanır. Aynı sorunun farklı modda gösterilmesi yeni özgün soru diye sayılmaz.

## İş akışı

1. Kaynak dosyası: resmî metnin güncel sürümü, bağlantı, madde/sayfa, erişim tarihi ve kullanım hakkı notu. PDF varsa önce metin çıkarımı, OCR gerekiyorsa madde numarası/sayı/olumsuzluk kontrolü.
2. Öğrenme hedefleri: her alt konuda hangi kavram, ayrım ve uygulama öğretilecek? Kaynak → hedef → soru eşlemesi kur.
3. Taslak üretimi: mevcut ücretsiz/elle kullanılan AI akışında 10–15 öğelik partiler. Yalnız sağlanan kaynağı kullan; her cevap ve açıklamaya dayanak ekle. Kaynakta olmayanı üretme. Ek ücretli API gerektirmez; kullanılan hesapların limitleri sürer.
4. Denetim: ikinci geçişte cevabı kaynakla karşılaştır; tek doğru seçenek, çeldiricilerin yanlışlığı, açıklama, dil, tekrar ve seviye kontrolü. Başka AI aracı yardımcı olabilir fakat iki AI'nin anlaşması doğruluk kanıtı değildir. Kullanıcı onayı; kritik veya yorum gerektiren içerikte alan uzmanı incelemesi önerilir.
5. Mobil kabul: üç seviyenin tümünde altı adımlı atölyeyi dene. Seçeneklerin taşmaması, yanlış geri bildirimleri, gerçek cevap kaydı ve puan geçmişi kontrol edilir. Sonra sürümlü yayın.

## Seviye ölçütleri

- Temel: tek kavram veya açık hükmü tanıma; açıkça ayrışan seçenekler.
- Gelişen: benzer kavramları, yetkileri, şartları veya istisnaları ayırma.
- İleri: birden çok bilgiyi kaynakça desteklenen kısa duruma uygulama. Uzun, muğlak veya aldatıcı metin tek başına zorluk değildir.

Bu ilk etiketler editör değerlendirmesidir; gerçek kullanım verisi biriktiğinde gözden geçirilir. Kullanıcı verisinden önce ölçülmüş zorluk veya sınav başarısı iddiası yapılmaz.

## Kaynak ve kullanım sınırı

İnternette açık bir PDF'nin ticari uygulamada yeniden kullanım izni olduğu varsayılmaz. Resmî mevzuattan yararlanılarak kendi anlatımımız ve özgün sorularımız hazırlanır; özel yayınların açıklama ve soru bankaları kopyalanmaz. Çıkmış ÖSYM soruları için ayrıca izin gerekir; soru dağılımı analizi ile soru metnini yeniden yayınlama farklı işlemlerdir. ÖSYM'nin [resmî soru kitapçığındaki hak bildirimi](https://dokuman.osym.gov.tr/pdfdokuman/2024/ALES-3/tsk_m17112024.pdf) bunu açıkça belirtir. YÖKDİL aşamasında pasajların da lisansı ayrıca kontrol edilmelidir.

## Mobil aktarım durumu

Editörün inceleme JSON'u doğrudan mobil yayın biçimi değildir. Yeni **Mobil aktarım** ekranı onaylı içerikleri konu/seviye/kaynak bilgileriyle ayrı bir mobil sözleşmeye dönüştürür. Mobil içe aktarıcı hatalı paketi reddeder ve aynı paketi atomik, sürümlü günceller; öğrenme geçmişini korur. Bulut dağıtımı, imzalı yayın ve mağaza yayını henüz tamamlanmış değildir. Bu geliştirme gerçek içerik onayı veya kendiliğinden cihaz yayını yapmaz.

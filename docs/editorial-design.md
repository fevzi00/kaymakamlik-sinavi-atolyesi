# Çalışma defteri tasarım yönü

Kullanıcı kararları: defter/kitap hissi + ciddi, kurumsal, sakin ve kaliteli; ferah yerleşim; odaklı soru ekranı; ölçülü hareket. Tasarım kullanıcıyla birlikte iterasyonla geliştirilecek.

## İki tema

- Açık taban `#FFFFFF`; ana aksiyon `#018558`, seri günleri `#BDE902`, küçük editoryal vurgu `#FEF031`.
- Koyu taban `#2B2B2C`; ana aksiyon `#88F4FF`, seri günleri `#1F9CE4`, küçük editoryal vurgu `#F50057`.
- Nötr kart, sınır, ikincil metin ve hata renkleri okunabilirlik için ayrıca tanımlanır. Parlak vurgu rengi üzerine uzun metin konulmaz.
- Tema düğmesi dört ana bölümün üstünde yer alır. İlk açılışta cihaz teması kullanılır; düğmeden yapılan açık/koyu seçimi `appearance.theme.v1` olarak cihazda kalır. Kaydetme başarısızsa kullanıcı uyarılır.

## Yerleşim

Başlıkta serif, arayüzde platformun sans-serif yazı karakteri. Yeni font indirilmez; çevrimdışı çalışır. Ana ekranda tarih, kısa editoryal başlık, küçük seri satırı, iki satır/üç sütun altı eş mod kutusu, hedef ve çalışma kısayolları vardır. Büyük yazıda metin ölçülerek bütün kutular aynı yükseklikte uzar; kesilmez. Çizgisel altı sembol özgün CustomPainter çizimleridir.

Alt menü: Bugün / Konular / Çalışma merkezim / İlerlemem. Soru çözümünde alt menü görünmez, odak korunur. Mod kutusu ilgili mod seçili olarak konu ekranına geçer. Tema ortak bileşenlerde kullanılır; YÖKDİL için ayrı marka renkleri daha sonra aynı temel üzerinden tanımlanabilir. YÖKDİL uygulaması bu değişiklikle oluşturulmadı.

## Çalışma serisi

Herhangi bir tamamlanmış normal öğrenme cevabı bulunan yerel takvim günü aktiftir. Günlük hedefe ulaşma şartı aranmaz. Bugün boşsa dün biten seri korunur; dün de boşsa sıfırdır. Aynı günün birçok cevabı seriyi artırmaz. Pilot incelemeler dahil değildir. Hesaplar birbirinden ayrıdır; geçmiş cihaz saati/saat dilimi değişimlerine göre yeniden gruplanır.

## Doğrulama / önizlemeler

`test/design_review_test.dart` açık ve koyu ana ekranı, dört alt menü hedefini, tema tercihini, seri hesabını ve 320px / %150 yazı ölçeğinde altı modu test eder. `build/design-review/home-light.png` ve `home-dark.png` gerçek Flutter widget render çıktılarıdır; demo test verileri kullanır. Önizleme fontları Windows'ta yerel Georgia ve Flutter SDK Roboto dosyalarından sadece test sürecine yüklenir; uygulamaya sistem fontu kopyalanmaz. Cihazdaki serif karşılığı farklı görünebilir. Gerçek cihaz ve ekran okuyucu kabul kontrolü ayrıca yapılmalıdır.

Soru, mod seçimi, konu listesi ve geri bildirim yüzeylerindeki sabit açık renkler tema renklerine geçirildi. Pilot/debug alanı kapsamlı görsel yenilemenin odağı değildir. Önceden kaldırılan yarım oturum uyarısı ve Karar Pusulası gerekçe alanı geri eklenmedi.

## Konu defteri ve çalışma hazırlığı

Konu defteri Türkçe büyük/küçük harf duyarlı normalizasyonla arama, altı mod arasında geçiş ve yalnızca uygun içerik bulunan konuları gösterme filtresi içerir. Ana ekrandan seçilen mod konu ve çalışma hazırlığına taşınır. Kartlardaki uygun soru sayısı gerçek oturum ayrıştırıcısı ve kullanıcıya özel havuz kurallarıyla hesaplanır; hatalı doğru-şık indeksi bulunan sorular sayılmaz ve oturuma alınmaz. Konu kapsamı çubuğu tüm konuya aittir, seçili moddaki başarı oranını ifade etmez.

Çalışma hazırlığında soru havuzu, öğrenme biçimi ve uzunluk seçimi kaydırılabilir; gerçek oturum uzunluğu özeti ve başlat düğmesi alt bölümde sabittir. Uygun soru yoksa başlatma kapalıdır. Koyu temada seçili filtre yazısı ve onay işareti açık vurgu rengini kullanır.

`test/subject_catalog_test.dart` havuzlarda hesap ayrımını, mod uyumunu, bozuk soru elemesini, Türkçe aramayı, konu→hazırlık→oturum geçişini ve dar ekranda sabit başlatma düğmesini kontrol eder. Görsel test ayrıca `subjects-light.png`, `subjects-dark.png`, `setup-dark.png` önizlemelerini üretir ve koyu tema seçili filtre metin rengini doğrular.

## Soru çözme ve sonuç defteri

Soru ekranında ince ilerleme çizgisi, mod sembolü, konu adı ve soru sayacı kullanılır. Çoktan seçmeli, doğru/yanlış ve Karar Pusulası seçenekleri `AnswerOption` bileşenini paylaşır. Doğru ve seçilen yanlış cevap renk yanında metin ve simgeyle ayrılır. Doğru/yanlış seçenekleri büyük yazıda yatay sıkışmaması için alt alta yerleştirilir. Bilgi kartının referansı ayrı yüzeyde, boşluk doldurma alanı ortak temayla gösterilir.

Cevap geri bildiriminde açıklama bağımsız kayar; devam düğmesi ve kayıt hatası mesajı görünür kalır. Kaydın bitmesi beklenir; devam işlemi eşzamanlı ikinci çağrıya kilitlenir. Başarısız kayıt tekrar denenebilir. Hareket azaltma tercihi sayfa geçişinde gözetilir. Yarım oturuma dönüş uyarısı ve Karar Pusulası gerekçe alanı eklenmedi.

Çalışma özeti, cevap/doğru veya hatırlanan/tekrar sayıları ve oturuma ait oranı gösterir. Referans defterinde “Tekrar edilecek” ile “Tüm cevaplar” filtreleri vardır; açıklamalar açılır kartlardan okunup seçilebilir. Boş sonuç yüzde başarı veya başarılı kayıt iddiası göstermez. Öz değerlendirme oranı otomatik bilgi ölçümü olarak sunulmaz. Referans metinleri soru geri bildirimi ve özet için `task_reference.dart` üzerinden ortak üretilir; aynı açıklama iki kez basılmaz.

`test/session_design_test.dart`: uzun açıklama, 320px / %150 yazı, kayıt hatasından dönüş, çift dokunma, kayıt bekleme, iki temada sonuç filtreleri, boş/öz değerlendirme sonucu ve referans tekrarını test eder. `design_review_test.dart` gerçek oturum→geri bildirim→sonuç geçişini de çalıştırır; `question-dark.png`, `feedback-dark.png`, `result-dark.png` demo verili Flutter çıktılarıdır. Bu doğrulama gerçek cihaz veya iOS derlemesi yerine geçmez.

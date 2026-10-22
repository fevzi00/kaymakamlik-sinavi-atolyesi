# Çok konulu içerik kütüphanesi

## Bu sürümün kapsamı

Yerel yönetim paneli artık tek çalışma alanı yerine ders → konu → alt konu ağacıdır. Kaymakamlık önceliği korunur; YÖKDİL sınav seçimi ve bulut yayını bu sürümde yoktur. Mobil pilot ve ilerleme veritabanı değiştirilmedi.

### Başlangıç / taşıma

Paneli normal kullandığın **aynı adres ve porttan** aç. Tarayıcı IndexedDB kaydı bu adrese bağlıdır. Eski `workspace` ve `before-restore` kayıtları okunup yeni `library-v1` kaydında ilk alt konuya taşınır. Soru kimlikleri, onaylar, notlar ve kaynak bilgileri korunur. Eski kayıtlar güvenlik için silinmez; geçiş yeniden yapılmaz. Bozuk eski veri boş veriyle değiştirilmez.

Atölyede “← Konu kütüphanesi” ile ağaç ekranına dön. Her alt konu kendi sorularını, özetini, kavramlarını, erişim etiketini ve üretim kaynak kopyasını saklar. Son açılan alt konu, sayfa tekrar açıldığında yüklenir. Ders/konu adlarını kütüphanedeki Düzenle ile değiştir; tek tek sorular başka konuya taşınmaz. Bütün konu dalı geçerli bir üst kayda taşınabilir.

### Ortak kaynaklar

1. Ortak kaynaklar → Yeni kaynak: ad, bağlantı/yayın bilgisi, kontrol tarihi ve metin.
2. PDF’den metin al veya doğrudan yapıştır. Sayfa aralığı ve OCR, önceki ücretsiz yerel işleme akışını kullanır. Gerçek taranmış PDF ile uçtan uca doğrulama hâlâ bekliyor.
3. “Metinden bölüm oluştur” tüm metnin başlangıç kopyasını ekler. Bölüm adını, madde/sayfa konumunu ve kullanılacak metni düzenle. “Boş bölüm ekle” ile ayrı bölümler oluşturabilirsin.
4. Alt konu → Kaynak & üretim → Ortak kaynak bölümleri: bir veya birden fazla bölüm seç; “Bölümleri üretime al” ile onaylı değiştirme yap.

Bir kaynak birçok konuya bağlanabilir, bir konu birçok kaynağı kullanabilir. Bölümler üretime alınırken başlık/konum/tarih ve bölüm metni birleştirilir. Tarihlerden biri eksikse birleşik tarih boş kalır; hepsi doluysa en eski tarih kullanılır. Bu işlem kaynak onayı veya hukuki doğruluk denetimi değildir.

Kaynak/bölüm metnini değiştirmek eski soruların veya mevcut üretim metinlerinin üzerine yazmaz. Konuda yeniden “Bölümleri üretime al” seçilmedikçe eski kopya korunur. PDF veya tek-alan kaynağını hazırladıktan sonra “Bu çalışma kaynağını kütüphaneye ekle” ile ortak kaynak oluşturabilirsin; kullanmak için bölümü seçmen gerekir.

### İçerik masası

- Metin, yanıt, açıklama veya kaynakta Türkçe arama; tür/durum/eksik alan/arşiv filtreleri.
- Görünen soruları toplu seçme; filtre değişince seçim temizlenir.
- Toplu onay / incelemeye alma; eksik alan uyarıları kullanıcının önceki kararına uygun biçimde engel değildir.
- Geri alınabilir arşiv ve arşivden çıkarma. Arşivdeki sorular paket önizlemesine girmez.
- Aynı tür ve metindeki aktif soruları yan yana karşılaştırma: yanıt, seçenekler, açıklama, kaynak ve tarih. İkisini koruyabilir veya bir kopyayı arşivleyebilirsin. Anlamsal AI benzerlik taraması yoktur.
- Kalıcı silme açık onay gerektirir. Kütüphanedeki bir dalı silmek alt konuları, soruları, bölüm bağlantılarını ve alt konu kurtarma kopyalarını kaldırır; ortak kaynakları kaldırmaz. Ortak kaynağı silmek bağlantıları kaldırır, sorulardaki tarihsel kaynak kopyalarını değiştirmez.

### Yedekleme ve çakışmalar

Kütüphane yedeği bütün ağacı, çalışma alanlarını, kaynakları, bölümleri ve bağlantıları içerir. Atölyenin tek alt konu yedeği ayrı biçimdir. Yanlış türde dosya reddedilir. Kütüphane geri yükleme 30 MB sınırındadır; biçim ve bağlantılar doğrulanır, kullanıcı onayı alınır, mevcut kayıt için indirme başlatılır ve aynı IndexedDB işleminde bir `library-before-restore` güvenlik kopyası tutulur. İndirme işleminin tarayıcıda gerçekten tamamlandığını kontrol et. “Geri yükleme öncesi kopyayı indir” düğmesi bu güvenlik kopyasını indirir; geri dönüş yedek yükleme alanından yapılır.

Her kayıt sürüm numarası taşır. Başka sekme önce kaydederse eski sekmenin yazımı reddedilir; sessiz üzerine yazma yoktur. Eski sekmede yedeği indirip yenile. Bu bulut ekip işbirliği veya hesap bazlı güvenlik değildir. Otomatik sekmeler arası birleştirme yoktur. Yerel tarayıcı verisi silinirse yedeksiz içerik kaybolur.

Mobil inceleme raporu hâlâ ayrı localStorage kaydındadır; kütüphane yedeğine dahil değildir. Ham rapor indirme düğmesini ayrıca kullan.

## Doğrulama

Otomatik testler: eski veriyi/kurtarma kopyasını taşıma, eşzamanlı başlangıç, ayrı konu kayıtları, eski sekme yazımını reddetme, yedek doğrulama, yanlış ağaç/linkleri reddetme, kaynak birleştirme, dal silme kapsamı, arşiv ve paket filtresi.

Tarayıcı smoke testi kullanıcı verisinden ayrı `127.0.0.1:5174` origin'inde yapıldı: ikinci alt konu oluşturma, kaynak ve isimli bölüm kaydetme, yeni konuya test taslağı ekleme, arama filtresi, diğer konunun içerik izolasyonu ve ekran yerleşimi. Bu test verileri normal 5173 kütüphanesine yazılmadı. Silme/yedek yükleme işlemleri gerçek kullanıcı verisinde çalıştırılmadı. PDF/OCR, her mobil boyut ve kapsamlı erişilebilirlik denetimi bu smoke testine dahil değildir.

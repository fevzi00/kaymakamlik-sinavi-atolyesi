# Bilgi Akışı — 13 Ekim 2026

Yeni mobil öğrenme modu: ders ve konu bazlı, doğrudan bilgi gösteren kaydırılabilir kartlar. Ana sayfada altı etkinlik kutusunun hemen altında **Bilgi Akışı** kartı; toplam öğrenme biçimi sayacı 07. Altı mevcut ölçme/etkinlik modu ve 3×2 kutu düzeni korunur. Bilgi Akışı ayrı okuma modu olarak açılır; Konu Atölyesinin altı mod zorunluluğuna eklenmez.

## Kullanıcı akışı

1. Bugün → Bilgi Akışı → konu seç.
2. Kartta konu/kavram, bilgi, varsa kısa açıklama ve kaynak dayanağı doğrudan görünür. Cevap çevirme veya tekrar mod seçimi yoktur.
3. Sola kaydır veya **Geç**: sonraki kart. Sağa kaydır veya **Kaydet**: yerel kaydı tamamlayıp sonraki kart. Üstteki yer imi ilerlemeden kaydeder/kaldırır. Önceki kart düğmesi atlanan karta döner; kaydı kendiliğinden kaldırmaz.
4. Bilgi Akışı → **Kaydedilenler**, veya Çalışma merkezim → **Kaydettiğim bilgi kartları** ile yeniden oku. Ders, konu ve bilgi metninde Türkçe duyarlı arama vardır. Akış sonunda kartlar yeniden gezilebilir.

Kartların uzun metni kendi içinde kayar. Yatay hareketler karta uygulanır; düğmeler kaydırma kullanamayanlar için alternatif sağlar. Hızlı/mesafeli hareketler eşikle değerlendirilir, çıkış animasyonu vardır, cihazın hareket azaltma tercihi desteklenir. Kayıt sürerken yinelenen hareketler ve geri çıkış kilitlenir. Kayıt hatasında mevcut kart kalır ve tekrar denenebilir.

## İçerik

İlk havuz, cihazın içerik veritabanındaki erişilebilir bilgi kartlarından oluşur: `kind:flashcard`, `production_mode:flashcard` veya eski etiketsiz bilgi kartları. Önce Hatırla kayıtları, diğer soru türleri, bozuk/boş kartlar ve henüz erişim yetkisi olmayan premium içerikler alınmaz. Paneldeki taslaklar doğrudan mobile bağlanmaz: mevcut onaylı mobil aktarım hattı kullanılır.

Asıl bilgi `back` alanındadır; soru metni bilgi diye gösterilmez. Soru işareti içermeyen `front` kavram başlığı olarak kullanılabilir; aksi durumda varsa kazanım gösterilir. İçerik üretiminde `front` yalın kavram başlığı, `back` tek başına anlaşılabilen tam bir bilgi cümlesi, `explanation` gerekirse kısa ayrım olmalıdır. Mevcut kartın metni bu mod eklenirken yeniden yazılmadı. Sonraki içerik partileri bu standarda göre hazırlanabilir.

Konu kimliği ders ve konu kimliğinin birleşimidir; farklı derslerde aynı adlı konular karışmaz. Alt konu başlığı kartta görünür. Eski etiketsiz kartlar Temel bilgiler başlığında gruplanır.

## Kalıcı kayıt ve güncellemeler

`local_study_entries` tablosunda kullanıcıya özel `knowledge-flow-saved-v1` anahtarı: kart kimliği → UTC kayıt tarihi. Kayıt işlemi transaction içinde yapılır ve tekrarı tarihi değiştirmez. Soru işaretlileri ile ayrı tutulur. Cevap/puan/ustalık/seri/yanlış kaydı üretilmez.

Kart metni ayrıca kopyalanmaz; paket güncellenince güncel içerik gösterilir. Paketten çıkarılan veya erişimi kapanan kartın kaydı korunur, eski metni açığa çıkarılmaz; katalog erişilemeyen kayıt sayısını bildirir. Yeni veritabanı göçü veya bağımlılık eklenmedi. Cihazlar arası senkronizasyon mevcut değildir.

## Doğrulama

Yeni testler: ders/konu ayrımı, sadece uygun içerik, kullanıcı izolasyonu ve kayıt kalıcılığı, güncellenen/çıkarılan içerik, kaydırma yönleri, geri dönüş, tekrarlayan kayıt, başarısız kayıt, katalogdan okuyucuya geçiş, yeniden açılan kaydedilenler, üç tema, küçük ekran, uzun kart ve iki kat yazı boyutu. Görsel örnekler `tmp/knowledge-flow-light.png`, `tmp/knowledge-flow-dark.png`, `tmp/knowledge-flow-vibrant.png` (test içerikleri). Canlı admin kayıtlarına dokunulmadı.

Uygulamayı tamamen durdurup yeniden `flutter run` ile başlat. Ana sayfada yeni mod görünür. Sadece yeni Flutter kodunu açmak admin panelinde değişiklik oluşturmaz.

# Günlük hedef ve son 7 gün

Ana ekran → **Hedefim ve ilerlemem**. Günlük hedef seçenekleri 5, 10, 20, 30 ve 50 cevaptır; varsayılan 20. Seçim kullanıcıya özel `local_study_entries` kaydında tutulur, veritabanı şeması değişmez. Başarısız kayıtta kullanıcıya yeniden deneme mesajı gösterilir. Ana ekranın eski sabit 20 hedefi kaldırıldı.

Son 7 gün, bugün dahil cihazın yerel takvimindeki yedi gündür; boş günler de sıfır olarak görünür. Geleceğe tarihlenmiş kayıtlar dahil edilmez. Saat dilimi değişirse takvim gruplaması cihazın yeni yerel saatine göre yapılır. Senkronize olmuş olaylar silinmediğinden grafikte sayılmaya devam eder. Veriler bu cihazdaki geçmişi temsil eder, cihazlar arası eksiksiz geçmiş iddiası yoktur.

Grafik cevaplama sayısını gösterir, benzersiz soru veya başarı yüzdesini değil. Aynı sorunun farklı tekrarları ayrı cevap olarak sayılır. Önce Hatırla ve Bilgi kartı modlarının öz değerlendirme sayısı ayrıca belirtilir. Eski karışık oturumların olaylarında görev türü yoksa öz değerlendirme alt sayısına ayrılamaz. Konu kapsamı farklı çalışılan soru / mevcut soru oranıdır, öğrenme düzeyi değildir.

Hedef değişikliği cevapları ve eski günlerin miktarlarını değiştirmez. Tarihsel hedef serisi veya geçmiş günlere yeni hedefle başarı rozeti hesaplanmaz. Hedefin geçmiş sürümleri bu aşamada saklanmıyor.

Veri değişiklikleri, gece yarısı, uygulamanın öne gelmesi ve hesap değişimi ekranı yeniler. Hesap değişince önceki kullanıcının StreamBuilder anlık görüntüsü yeniden kullanılmaz. Pilot inceleme alanı normal ilerleme olayları yazmadığı için bu grafiklere dahil değildir.

Testler: varsayılan/sınır değerleri, kullanıcı izolasyonu, kayıt okuma, yıl değişiminde yedi günlük sınır, ileri tarihli olayların dışlanması, senkronize kayıtların korunması, cevapsız hedef değişikliğinde canlı yenileme, dar ekran hedef düzenleme. Gerçek cihaz görsel ve ekran okuyucu kabul testi ayrıca yapılmalıdır.

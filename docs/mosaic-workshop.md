# Mozaik Atölye — 14 Ekim 2026

Konu Atölyesi artık Mozaik Atölye. Her oturum 20 farklı mevcut içerikten oluşur:
6 quiz, 6 trueFalse, 6 fillBlank ve 2 compass; sıra karıştırılır. Kart ve recall
atölyeye dahil değildir, bağımsız öğrenme modları olarak korunur. Önce Hatırla'da
yazı alanı yoktur; zihinden hatırlama, cevabı açma ve öz değerlendirme vardır.

Ana sayfada büyük Mozaik kartı, mod kutularının üzerindedir. Başlığın yanındaki
günlük görev ders ve seviye seçtirmeden tüm erişilebilir ders/seviyelerden aynı
6/6/6/2 dağılımıyla rastgele oturum başlatır. Dar ekran/büyük yazıda düğme alt satıra geçer.

Puanlama: cevap başına 5, doğru cevap için +5. Konu atölyesinde seviye çarpanı
1/2/3; günlük görevde sabit 1, en fazla 200 puan. Günlük puanlar
`daily_mosaic:YYYY-MM-DD` anahtarlarıyla `local_study_entries` içinde ayrı tutulur.
Gün, son cevabın cihazdaki yerel tarihidir. Kullanıcı/gün başına tek kayıt vardır;
tekrar kaydetme veya aynı gün başka oturum puanı çoğaltmaz. 20 cevaptan azı görev
tamamlamaz. Normal atölye geçmişi `workshop:` kayıtlarında kalır; eski 6 adımlı
geçmiş kayıtları korunur ve geçmiş puanları yeniden hesaplanmaz.

Ana sayfadaki seri günlük Mozaik tamamlamalarını sayar; henüz bugünkü görev
bitmemişse dünkü kesintisiz seri korunur. Bir gün kaçırılırsa seri sıfırlanır.
Diğer ekranlardaki genel çalışma istatistikleri korunur. Görev ilk kez tamamlanınca
sonuçta sade ölçek/opaklık animasyonu görünür; azaltılmış hareket tercihi gözetilir.
Günlük ve normal puan geçmişleri ayrı kart listeleri ve toplam puanla sunulur.
Günlük kayıtlar mevcut yedek/geri yükleme biçimiyle de korunur.

Bilgi Akışı ekranları ve uygulama girişleri kaldırıldı. Eski kaydedilmiş kart
kimlikleri/verileri silinmedi; `knowledge_flow.dart` eski veriler için uyumluluk
katmanı olarak tutulur. Bağımsız Bilgi kartları modu korunur.
Öğrenci geri bildirimindeki kaynak bloğu ve deneme kataloğundaki kaynak URL'si
kaldırıldı; içerik paketlerinin kaynak doğrulama metaverisi değiştirilmedi.

Canlı tema: #FBF5A7 zemin, #FF97D0 / #FF62BB kart vurguları, #B331F1 vurgu;
okunabilir düğme/metin için koyu mor tamamlayıcı tonlar. Diğer temalar korunur.

## Mevcut kapsam sınırı

Yeni üretim yok. 8 ders × 3 seviyenin 22'si yeni 20 farklı soru şartını karşılar.
İleri Mahalli İdareler: trueFalse 5, fillBlank 5 (6 gerekiyor).
İleri Sosyo-Ekonomik Yapı: trueFalse 5, fillBlank 4 (6 gerekiyor).
Bu iki seçenek gerekçesiyle kapalıdır; sorular çoğaltılmaz veya zorluk etiketi
değiştirilmez. Günlük karma havuz yeni dağılımı karşılar.

Kontroller: tam Flutter test paketi, yeni 20 soru ve günlük görev uçtan uca
widget testleri, günlük tek kayıt/seri/kullanıcı ayrımı ve yedek testi, gerçek
yayımlanmış 3.321 içerikte ders/seviye uygunluk testi. Mağaza yayını yapılmadı.

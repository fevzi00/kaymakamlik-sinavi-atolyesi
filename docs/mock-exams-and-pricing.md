# Bölüm denemeleri ve paket kararı — 14 Ekim 2026

Kullanıcı kararı: tek ücretli paket, 499 TL. Önceki önerinin devamı olarak tek seferlik Tam Erişim; abonelik yok. Mağaza henüz kurulmadığından bu bir satış fiyatı yapılandırması değil ürün kararıdır. Canlı fiyat mağazadan alınmalı. Test sürümünde ücretsiz erişim korunur; satış/ödeme doğrulaması çalışıyor diye gösterilmez.

Ücretsiz demo hedefi: mevcut onaylı bankadan sabit örnek havuz (her dersin her modundan en fazla 2 soru), örnek Mozaik ve bir sabit bölüm denemesi. Rastgele yenilenen demo tüm bankayı açmamalı. Bu sınırlar henüz uygulanmadı; ücretli kilitler ancak gerçek mağaza doğrulaması ile birlikte etkinleştirilecek. Yeni soru üretilmez.

Denemeler: kültür 8 tarih + 8 sosyoekonomik yapı + 6 insan hakları; hukuk 18 anayasa + 20 idare; idari yapı 16 + mahalli 12; ekonomi 12. Toplam dört bölüm / 100 soru. Türkçe yok. Kaynak yılı 2025; resmî tam sınav veya kesin alt konu frekansı iddiası yok.

Her başlangıçta mevcut yayımlanmış, oynanabilir çoktan seçmeli havuzdan benzersiz sorular alınır. Ders kotası sabittir; alt konu kovaları rastgele sıraya konup dönüşümlü seçilir. Yetersiz içerikte sessiz kota düşürme/çoğaltma yapılmaz. Sırasıyla ders grupları korunur. Konuların tarihsel ÖSYM sıklığına göre ağırlıklandırıldığı iddia edilmez.

Süre sınırı yok, geçen süre ölçülür. Sorular arası gezinme, cevap değiştirme/temizleme, işaretleme, boşlarla bitirme onayı vardır. Doğrular/açıklamalar yalnız bitişte gösterilir. Başarı doğru/toplam yüzdesidir, resmî puan/net değildir. Sonuçlar kullanıcı bazlı yerel deneme geçmişinde ve çalışma yedeğinde tutulur. Tamamlanmamış deneme çıkış onayıyla bırakılır; otomatik devam kaydı yok. Deneme sonuçları öğrenme ustalık skoruna veya günlük Mozaik serisine eklenmez.

Canlı satış blokajları: Play Console hesabı ve doğrulaması, gerçek uygulama kimliği/imzası, ürün tanımı, sunucu kurulumu ve satın alma doğrulaması, kapalı test. Apple sonraki aşamada.

Doğrulama: tüm Flutter testleri 97/97 başarılı; `flutter analyze --no-pub` temiz; `flutter build apk --debug --no-pub` başarılı. Deneme testleri gerçek yayınlı bankada dört kotayı, benzersiz kimlikleri, eksik içerik korumasını, doğru/yanlış/boş hesabını, kullanıcı ayrımını, idempotent sonuç kaydını, yedek geri yüklemeyi ve bitişe kadar cevap gizlemeyi kapsar. Fiziksel cihazda bu yeni akış henüz denenmedi.

# Satın alma hazırlığı

> 17 Ekim güncellemesi: Uygulama hesabı yoktur. Güncel hesapsız satın alma
> mimarisi, sunucu dağıtımı ve satış öncesi eksikler
> [accountless-purchases.md](accountless-purchases.md) belgesinde. Aşağıdaki
> ilk hazırlık notları tarihsel kayıttır; hesap/giriş gereksinimi uygulanmayacak.

14 Ekim 2026 ürün kararı: tek seferlik **Tam Erişim, 499 TL**, sınırlı ücretsiz demo. İki ayrı ücretli plan yok. Mağaza ve doğrulama kurulana kadar test sürümündeki mevcut erişim korunur. Ayrıntı: `mock-exams-and-pricing.md`.

Bu aşama mağaza entegrasyonu değildir. Üyelik ekranı ve test edilebilir işlem
denetleyicisi eklendi; uygulama yalnız `UnavailablePurchaseGateway` kullanır.
Gerçek satış, fiyat, deneme süresi veya abonelik vaadi etkin değildir.
Mevcut ücretsiz/premium içerik işaretleri değiştirilmedi. Premium erişimi mevcut
`isPlayableContentPayload` kontrolünde kapalı kalır. Denetleyici erişim vermez.

İşlem denetleyicisi yalnız izin verilen mağaza ürünlerini listeler, eşzamanlı
satın alma/geri yüklemeyi engeller; iptal, bekleme, hata ve doğrulama durumlarını
ayırır. Kimliği uyuşmayan, süresi dolmuş veya iptal edilmiş doğrulama sonucunu
başarılı saymaz. Geri yükleme başarısızsa bekleyen ödeme yeni satın alıma açılmaz.
Fiyat ve koşul alanları mağaza adaptöründen gelmelidir; uygulamada fiyat uydurulmaz.

## Canlıya geçmeden kalan uygulama işleri

1. Kalıcı Android/iOS uygulama kimlikleri ve mağaza hesapları kesinleşmeli.
2. Ürün modeli (abonelik/tek seferlik), süre, fiyat ve ücretsiz kapsam seçilmeli;
   Play Console/App Store Connect ürünleri oluşturulmalı.
3. Gerçek `in_app_purchase` adaptörü bağlanmalı: işlem akışı uygulama açılırken
   dinlenmeli, pending/restored işlemler işlenmeli, doğrulama ve teslim sonrası
   complete/acknowledge yapılmalı; kapanıp açılma ve yeniden deneme desteklenmeli.
4. Kimlik doğrulamalı sunucu mağaza makbuzunu doğrulamalı; uygulama/ürün/kullanıcı
   eşleşmesi, tekrar kullanılan işlem, yenileme, iptal ve iade yönetilmeli.
   `VerifiedPurchase` tek başına güvenlik sınırı değildir; istemciden gelen başarılı
   bayrak kabul edilemez. Üretimde sahte gateway kullanılmamalı.
5. Doğrulanmış yetki çalışma oturumu, bilgi kartları ve ilerleme sorgularına aynı
   şekilde bağlanmalı. Çevrimdışı süre/sona erme ve hesap değiştirme politikası
   belirlenmeli; yerel çalışma kimliği bulut hesabı yerine kullanılmamalı.
6. Gizlilik/abonelik koşulları ve yönetim bağlantıları eklenmeli; iki mağazanın
   test ortamında satın alma, geri yükleme, bekleyen ödeme, iade, süre sonu ve
   uygulama kapandıktan sonra sonuçlanma senaryoları denenmeli.

Kaynaklar: https://pub.dev/packages/in_app_purchase ve
https://developer.android.com/google/play/billing/integrate

Üyelik ekranına ana sayfanın üstündeki rozet simgesinden erişilir.
Bu çalışma hiçbir soruyu değiştirmez veya yeni içerik üretmez.

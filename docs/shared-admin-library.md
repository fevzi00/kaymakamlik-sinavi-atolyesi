# Aynı bilgisayarda ortak admin kütüphanesi

13 Ekim 2026: `npm.cmd run dev` ile açılan panel, tarayıcıya özel IndexedDB yerine bilgisayardaki `.local/admin-library/library.json` dosyasını kullanır. Codex'in sağ paneli ve kullanıcının normal tarayıcısı aynı sunucuda aynı onayları görür. Dar ekran ile geniş ekranın yerleşimi farklı olabilir; sorular ve kararlar ortaktır.

## Kullanım

`apps/admin` içinde `npm.cmd run dev` çalıştır; sunucuyu açık tut. Adres `http://localhost:5173/`. Sayfanın üstündeki **Ortak kayıt** sürümü iki tarayıcıda da aynı olmalıdır. Soru kontrolünde kaydedilmiş değişiklikler yaklaşık 2,5 saniyede eşitlenir. Kaydedilmemiş bir not/düzenleme varken otomatik yenileme durur. Eşzamanlı kayıt çakışmasında eski ekran yenisini ezemez; hata açıkça gösterilir, kullanıcı notunu yedekleyip güncel ekranı açmalıdır.

Üretim editörü ve mobil paket seçimi açıkken kullanıcı seçimini bozmamak için otomatik veri değiştirilmez; kayıtta sürüm karşılaştırması uygulanır. Yeni görünüm gerekirse ekranı yeniden aç. Tarayıcıdaki filtre ve soru konumu kişisel kalır.

## Koruma ve ilk bağlantı

- İlk ortak dosya, önceki turda doğrulanmış 13 Ekim 12:06 UTC kütüphane yedeğinden kopyalandı. Başlangıç referansı `baseline.json` dosyasındadır. Ortak dosya yoksa otomatik boş banka oluşturulmaz.
- İlk bağlanan tarayıcı kendi kütüphanesini gönderir. Sunucu önce tam kopyasını `backups/browser-<sha256>.json` olarak korur. Eski taslak kopyası onayları geri alamaz. Bağımsız yeni kararlar birleştirilir; iki ayrı düzenleme çakışırsa geçiş durur ve eski tarayıcı yedeği indirilebilir.
- Eski IndexedDB içeriği silinmez. Başarılı geçiş yalnız `shared-connected-v1` işaretini ekler. Yeni kararlar ortak dosyada tutulur; sunucu yokken sessizce tarayıcıya kayıt yapılmaz.
- Her kayıt önceki kopyayı `backups/previous-<sha256>.json` dosyasında korur. Asıl dosya geçici dosya + atomik yeniden adlandırma ile değiştirilir. İşlemler tek sunucuda sıraya alınır; revizyon karşılaştırması eski yazmayı reddeder.
- Yedek geri yüklemede yayıncı sürümü korunur; önceki banka `before-restore.json` dosyasından indirilebilir.
- `.local/` Git dışında tutulur. Bankayı başka bilgisayara taşımak için **Yedekler → Kütüphane yedeği indir** kullanılır. Otomatik dosya yedekleri zamanla yer kaplar; bu değişiklikte hiçbir eski yedek silinmedi.

## Sınırlar ve doğrulama

Bu, yalnız bilgisayarda çalışan Vite geliştirme sunucusunun yerel servisidir. Bulut eşitlemesi veya mobil yayın değildir. Üretim `dist` / `vite preview` eski yerel tarayıcı modundadır ve **Yerel tarayıcı kaydı** gösterir; ortak çalışma için `npm.cmd run dev` kullanılır. Middleware loopback istemci, localhost Host, aynı Origin ve özel JSON başlığı ister; ağdaki diğer cihazlara açılmaz. Yeni ücretli servis veya hesap gerekmez.

Geçişte iki tarayıcı kopyası görüldü: 1182 soruluk biri 368 onay, 18 düzeltme, 20 arşiv; diğeri sıfır karar. İkisi de ortak bankayla çakışmasız uzlaştırıldı. Toplam 1182; aktif 1162 (776 taslak, 18 düzeltme, 368 onay); arşiv 20.

`shared-library.test.mjs`: eski taslakların onayları geri alamaması, bağımsız karar birleştirme, çelişkilerin atomik reddi, tarayıcı/önceki kopya yedekleri, sunucu yeniden açılışı, eşzamanlı yazma ve ağ erişimi kontrolleri. Windows sandbox atomik yeniden adlandırmayı engellerse aynı test geçici test dizininde normal yetkiyle çalıştırılır; üretim bankasında deneme kararı verilmez.

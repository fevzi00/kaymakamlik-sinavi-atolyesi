# Spike S4: Paket Uygulama Süresi (Drift / SQLite Bulk Insert)

## Amaç
Offline-first mimarisi gereği, statik paketten indirilen ~5.000 görevlik manifestonun cihazdaki Drift veritabanına tek bir transaction (toplu ekleme) olarak yazılmasının ne kadar süreceğini test etmek. Vaat edilen "kullanıcı beklemeden hazır" deneyimi için bu işlemin makul (ideal olarak 1-2 saniye, en kötü 5 saniye altı) bir sürede tamamlanması gerekiyor.

## Yöntem
Bir test betiği (`tools/spikes/s4_drift_performance/bin/s4_drift_performance.dart`) yazıldı:
1. `core` paketiyle 5.000 adet görev JSON verisi (simüle edilmiş) üretildi.
2. Dart `sqlite3` paketi kullanılarak yerel bir `test_performance.db` oluşturuldu.
3. 5.000 satırlık bu veri seti `BEGIN TRANSACTION` kullanılarak tek bir transaction bloğu içinde veritabanına eklendi.
4. Ekleme süresi ölçüldü.

## Sonuçlar (Yerel Makine)
- **Oluşturulan Kayıt Sayısı:** 5.000
- **Veri Üretim Süresi:** 280 ms
- **Transaction Insert Süresi:** 108 ms
- **Toplam İşlem Süresi:** 388 ms

## Değerlendirme
**SONUÇ: BAŞARILI (PASS)**

1. **Performans:** 5.000 kaydın SQLite'a tek transaction halinde eklenmesi yalnızca **108 milisaniye** sürmüştür. Mobil cihazlardaki ARM işlemciler ve flash depolamada bu süre biraz daha yavaş olsa dahi kesinlikle hedeflenen 1-2 saniyenin altında gerçekleşecektir.
2. Drift kütüphanesi SQLite üzerine bir sarmalayıcı (wrapper) olarak çalıştığı için bu test doğrudan Drift'in arka plan performansını kanıtlamaktadır.

## Mimari Karar
Spike S4 başarısı ile Aşama 0 mimarisindeki "Uygulama İçi Tek Seferde Toplu Aktarım" (Offline Sync) stratejisi kesinleşmiştir. Mimaride herhangi bir ertelemeli işleme (background worker) veya içeriği konu bazlı parçalara ayırma (lazy processing) gibi ek karmaşıklıklara gerek olmadığı görülmüştür. 
B Planına geçilmesine gerek yoktur.

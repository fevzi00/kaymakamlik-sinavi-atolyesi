# Spike S2: JSON Schema Doğrulaması

## Amaç
Uygulama genelinde (istemci, sunucu, veritabanı) "Tek Doğru Kaynağı" (Single Source of Truth) olarak belirlenen JSON şemalarının (`contracts/`) Supabase / Postgres seviyesinde natively doğrulanıp doğrulanamayacağını görmek. Veritabanı bunu natively yapabiliyorsa TypeScript'te veya Edge Function'da ek doğrulama yazmaya gerek kalmayacaktır.

## Yöntem
1. Supabase Postgres ortamında `pg_jsonschema` extension'ının etkinleştirilebilir olduğu `01_core_schema.sql` migration dosyası ile denendi.
2. `supabase tests db` komutu ve pgTAP kullanılarak bir `02_jsonschema_test.sql` dosyası çalıştırıldı.
3. Test dosyasında `jsonb_matches_schema` fonksiyonu kullanılarak örnek bir JSON şeması (`{"type": "object", "properties": {"a": {"type": "number"}}}`) ile test verisi `{"a": 1}` karşılaştırıldı.

## Sonuçlar
- **`pg_jsonschema` Erişilebilirliği:** Evet, Supabase yerel ve bulut ortamında natively desteklenmektedir.
- **pgTAP Test Sonucu:** Başarılı (PASS). `jsonb_matches_schema` fonksiyonu şemayı parse edip veriyi doğru bir şekilde valide etmiştir.

## Değerlendirme
**SONUÇ: BAŞARILI (PASS)**

Veritabanında doğrudan JSON Schema doğrulaması yapabiliyoruz. Bu sayede `content_versions` tablosuna (örneğin) bir `CHECK` kısıtlaması (constraint) ekleyerek, bozuk veya eksik içeriklerin veritabanına girmesini native seviyede engelleyebiliriz.

## Mimari Karar
Spike S2'nin başarısıyla, mimarimizdeki "Veri Tutarlılığı" yaklaşımı netleşti:
- Şemalar `contracts/` klasöründe tek bir kopya halinde tutulacak.
- İçerik ekleme/güncelleme anında `pg_jsonschema` ile veritabanı constraint'i üzerinden otomatik validate edilecek. 
- Ayrı bir Edge Function (`validate-content`) yazılmasına gerek kalmamıştır.
B Planına geçilmesine gerek yoktur.

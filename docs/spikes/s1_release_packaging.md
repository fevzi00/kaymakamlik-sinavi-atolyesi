# Spike S1: Release Paketi Üretimi ve Sıkıştırma

## Amaç
Tüm içerik güncellemelerini (yaklaşık 5.000 görev/nesne) tek bir JSON dosyası olarak derlemek, sıkıştırmak ve mobil cihazlara indirmek. $0 Egress/CPU hedefine (Cloudflare vb. üzerinden statik barındırma ile) ulaşabilmek için bu dosyanın < 8MB olması ve üretim süresinin kabul edilebilir sınırlar (örn. Edge Function sınırları veya kısa GitHub Actions) içinde olması gerekmektedir.

## Yöntem
Bir test betiği (`tools/spikes/s1_release_packaging/bin/s1_release_packaging.dart`) yazıldı:
1. `core` paketindeki UUIDv7 jeneratörü ile 5.000 sahte (synthetic) nesne üretildi.
2. 2.500 adet `TermPayload` (Kavram + Uzun Tanım + Alias) oluşturuldu.
3. 2.500 adet `FactPayload` (Önerme + Prompt + Alias) oluşturuldu.
4. Toplam 5.000 nesnelik manifest dosyası `dart:convert` (jsonEncode) ile serialize edildi.
5. `utf8` ile byte dizisine çevrilip `gzip` algoritması kullanılarak sıkıştırıldı.
6. İşlem sırasında süreler ve boyutlar ölçüldü.

## Sonuçlar (Yerel Makine, Windows Dart VM)
- **Oluşturulan Nesne Sayısı:** 5.000
- **Nesne Üretim Süresi:** 338 ms
- **JSON Serileştirme Süresi:** 79 ms
- **UTF-8 Kodlama Süresi:** 41 ms
- **Gzip Sıkıştırma Süresi:** 60 ms
- **Toplam İşlem Süresi:** ~518 ms
- **Ham JSON Boyutu:** 1.52 MB
- **Gzip Sıkıştırılmış Boyut:** 0.20 MB (200 KB)

## Değerlendirme
**SONUÇ: BAŞARILI (PASS)**

1. **Boyut:** Beklenen içerik hacminden (yaklaşık 5.000 görev) oluşturulan veri 200 KB boyutundadır. Hedeflenen 8 MB üst sınırının yaklaşık **1/40'ı** kadar bir alan kaplamaktadır. Bu sayede tüm içeriğin tek bir statik dosya olarak dağıtılması ($0 egress stratejisi) mükemmel bir şekilde uygundur.
2. **Süre:** Tüm nesne üretimi ve sıkıştırma işlemleri ~500 ms sürdü. Veritabanından (Postgres) okunması bu süreyi bir miktar uzatsa bile, hem Supabase Edge Functions (1 saniye - 10 saniye limitleri) hem de ücretsiz GitHub Actions (dakikalarca çalışabilir) içinde çok rahatlıkla çalıştırılabilir.

## Mimari Karar
Spike S1'in başarısı, Aşama 0 mimarisinde önerilen "Bütünleşik (Monolithic) Release Manifest" stratejisini doğruladı. Bu strateji ile:
- Herhangi bir sunucu yönlendirmesi veya dinamik API sorgusu gerekmeden, statik olarak (örn. Cloudflare Pages) içerik paketi sunulacak.
- Cihaz tarafı indirme hızı, mobil ağlarda bile (200 KB = saniyenin küçük bir kesri) neredeyse anında gerçekleşecek.
- Uygulamanın çevrimdışı (offline-first) çalışma vaadi kolaylıkla desteklenecek.

B Planına (içeriği konu bazlı parçalara bölme) şu an için **gerek yoktur**.

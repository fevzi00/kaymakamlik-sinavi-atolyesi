# Konu Atölyesi, seçenekli boşluk ve deneme şablonları

> Tarihsel belge. Güncel 20 soruluk Mozaik için `mosaic-workshop.md`, çalışan bölüm denemeleri ve tek paket kararı için `mock-exams-and-pricing.md` geçerlidir. Aşağıdaki altı adımlı atölye ve denemelerin kapalı olduğu ifadeleri eski sürüme aittir.

## Ürün akışları

- Ana ekrandaki altı eş kutu korunur. Bir mod → konu → doğrudan çalışma; ikinci mod/oturum tasarlama ekranı yok. Varsayılan en fazla 10 uyumlu soru. Çalışma merkezindeki özel havuz seçimi eski hazırlık ekranını kullanabilir.
- Boşluk doldurmada klavye yok, seçeneklere dokunulur. `Önce Hatırla` ayrı bir geri çağırma modu olduğu için yazılı düşünme alanını korur.
- Yeni giriş: **Konu Atölyesi** (geçici ürün adı; alternatifler Öğrenme Rotası, Konu Keşfi, Bilgi Yolculuğu). Konu → Temel/Gelişen/İleri → altı adımlı öğretim.
- Yeni giriş: **Deneme atölyesi**. Şimdilik yalnızca dağılım şablonları, çalıştırılabilir deneme yok.
- Aynı tema düğmesi açık → koyu → canlı → açık döngüsünü kullanır. Canlı tema mat turuncu (`#D89860`) taban ve pembe/yeşil/kırmızı mod yüzeyleri kullanır. Koyu metin tonları kontrast için seçilmiştir; `appearance.theme.v1 = vibrant` olarak saklanır.

## İçerik sözleşmesi ve mevcut veri sınırı

`payload.difficulty` kanonik olarak 1/2/3: temel/gelişen/ileri. Mobil uyumluluk katmanı ayrıca easy/medium/hard metinlerini okur. Etiketsiz içerik otomatik olarak sınıflandırılmaz ve atölyeye alınmaz. Seviye seçimi yalnızca soru sayısını değiştirmez; seçilen etiketteki içerikleri filtreler.

Boşluk için kanonik biçim:

```json
{"template":"Örnek ___", "blanks":[{"answers":["doğru kavram"]}], "distractors":["diğer kavram","başka kavram"], "difficulty":1}
```

Konu eşlemesi mevcut yayın/senkronizasyon katmanının kullandığı `subject_id` veya `subject` alanından gelir. Eski yerel verilerdeki string `options` dizisi de okunur. Doğru cevabın eşanlamlıları yanlış seçenek olarak alınmaz; seçenekler Türkçe harf normalizasyonuyla tekilleştirilir. En az bir gerçek çeldirici yoksa soru, seçenekli boşluk modundan çıkarılır; uygun olduğunda Önce Hatırla'da kullanılabilir. Farklı soruların cevapları rastgele çeldiriciye dönüştürülmez.

Bilinen `q_idare_3 / v1_local` demo kaydına, beklenen eski cevabı hâlâ taşıyorsa eksik seçenekler eklenir; kullanıcı tarafından yazılmış diğer içeriklere dokunulmaz. Pilot JSON'daki beş boşluk sorusunun seçenekleri eklendi. Pilot hâlâ yayınlanmamış inceleme içeriğidir, gerçek puan/ilerlemeye karışmaz.

Editörde isteğe bağlı seviye alanı ve boşluk seçenekleri düzenlenebilir; AI içe aktarımı seviye önerisini taslak olarak saklar. Eski yedekler etiketsiz kalır. İnceleme paketi hâlâ doğrudan mobil yayın paketi değildir; otomatik yayın hattı bu çalışmada eklenmedi. Sözleşmeler ve `20261009120000_workshop_content_metadata.sql` göçü yeni alanları tanımlar. Göç dosyası oluşturuldu; uzak veritabanına uygulanmadı.

## Altı adımlı atölye ve kişisel puan

Sıra: bilgi kartı → doğru/yanlış → seçenekli boşluk → çoktan seçmeli → Önce Hatırla → Karar Pusulası. Her adımda referans geri bildirimi vardır. İçerik varsa farklı sorular seçilir; aynı kavramın başka biçimde yeniden hatırlanması için aynı kaynak soru farklı adımda kullanılabilir. Her cevap ayrı olay kimliği taşır. Her adım kendi mod adıyla kaydedilir; öz değerlendirme olayları nesnel cevaplar gibi etiketlenmez.

Bir seviyede altı moddan biri için uygun içerik yoksa başlangıç kapalıdır ve eksik modlar listelenir. Mevcut etiketsiz veya eksik içerik bankası nedeniyle bazı/çoğu seviyenin içerik beklemesi normaldir. Üretimdeki içeriklerin tamamlandığı iddia edilmez; altı modlu yürütme motoru test içerikleriyle uçtan uca doğrulanır.

Puan = `(tamamlanan adım × 5 + nesnel doğru cevap × 5) × seviye`. Kart ve Önce Hatırla öz değerlendirmesine doğruluk bonusu yoktur; katılım puanı vardır. Tam altı adım bittiğinde puan yazılır. Sıralama, rekabet veya sınav başarı tahmini değildir. Sonuç ekranında karma cevap yüzdesi yerine puan gösterilir.

Geçmiş, cihazdaki `local_study_entries` tablosunda kullanıcıya özel `workshop:<ilk-olay-id>` anahtarıyla tutulur. `INSERT OR IGNORE` yeniden denemede çift puanı engeller. İlerleme ve tamamlanma kaydı tek veritabanı işleminde yazılır. Tablo en yeni tarihten eskiye sıralanır; tarih/saat, konu, seviye ve puan içerir. Bulut senkronizasyonu ve cihazlar arası puan geçmişi bu sürümde yoktur. Yarım oturum uyarısı veya devam ettirme sistemi geri eklenmedi.

## Deneme dağılımı

Referans: 6 Aralık 2025 sınavının [resmî 2025/2 ilanı](https://ardanuc.gov.tr/kaymakam-adayligi-sinav-ilani-2025), 21 Ekim 2025 yayınlı. Gelecekteki sınav için aynı dağılım garanti edilmez. Şablon sürümü `kaymakam-2025-2-without-turkish-v1`.

| Uygulamaya özel grup | Ders kotaları | Toplam |
| --- | --- | ---: |
| Tarih, toplum ve haklar | İnkılap tarihi 8; sosyo-ekonomik yapı 8; insan hakları 6 | 22 |
| Hukuk temelleri | Anayasa 18; idare 20 | 38 |
| İdari yapı ve yerel yönetimler | İdari yapı 16; mahalli idareler 12 | 28 |
| Ekonomi | Ekonomi 12 | 12 |

Türkçe çıkarılmış bu dört grup toplam 100 sorudur; tam resmî sınav değildir. Gruplama uygulamanın pedagojik tercihidir. Alt konu kotaları henüz boş: yalnızca kamuya açık sınırlı soru örneklerinden tam dağılım uydurulmadı. `topicQuotas` alanları geçmiş soru incelemesiyle doldurulmalı, ders toplamlarına eşit olacak şekilde onaylanmalı. Ardından yayınlanabilir içerik/izin kontrolü, soru bankası yeterliliği, deneme oluşturucu, süre ve değerlendirme akışı ayrı aşamada bağlanacak. Bu sürüm soru üretmez veya sınavı başlatmaz.

## Doğrulama

`workshop_features_test.dart`: seçilen seviyeye kesin uyum, altı mod sırası, eksik içerik koruması, seçenek normalizasyonu, hesap ayrımı, tarih sırası, çift puan önleme, doğrudan konu başlangıcı, altı etkinliğin tamamlanması ve puan tablosu, üç tema döngüsü ve deneme kotaları.

`design_review_test.dart`: gerçek Flutter çıktıları `home-vibrant.png`, `workshop-levels-vibrant.png`, `mock-catalog-vibrant.png`. Önizlemeler test verileriyle üretilir. Gerçek cihaz, iOS ve uzak SQL göçü doğrulaması ayrıca gereklidir.

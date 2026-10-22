# Soru üretimi kapanış kaydı

> Sonraki karar: kullanıcı 14 Ekim’de bütün aktif içerikleri toplu onaylayıp yayınlamayı istedi. İşlem tamamlandı: revizyon818,3321 onaylı, taslak0, mobil v3/3321. Aşağıdaki revizyon816 tablosu üretim kapanışının tarihsel görüntüsüdür. Güncel yayın: [14 Ekim yayın kaydı](content-release-2026-10-14.md). Soru üretimi kapalı kalır.

14 Ekim 2026. Kullanıcının 13 Ekim’deki açık kararı: **bu çalışma son soru üretim aşamasıdır; bundan sonra yeni soru üretimi yapılmayacak.** Bu karar `AGENTS.md` içinde kalıcıdır. Genel “devam et” talebi üretimi yeniden başlatmaz.

## Son parti

Öncelik, aktif havuzu daha küçük olan Türkiye’nin İdari Yapısı ve Türkiye’de Mahalli İdareler derslerine verildi. Bu bir geçmiş sınav sorularının sayısal sıklık analizi değildir; mevcut havuz ve seçilmiş kaynak kesitleriyle verilmiş kapsam kararıdır. Büyük havuzlu Anayasa ve İnsan Hakları derslerine bu son partide yeni paket eklenmedi.

12 paket × 24 = **288 özgün, elle yazılmış taslak etkinlik**. Paket başına 9 klasik çoktan seçmeli soru; doğru/yanlış, seçenekli boşluk, bilgi kartı, Önce Hatırla ve Karar Pusulasında üçer etkinlik. Her pakette altı yöntem ve her yöntemde üç seviye vardır. Toplam 108 klasik soru + diğer yöntemlerde 180 etkinliktir; “288 klasik sınav sorusu” değildir. Modlar aynı kazanımı pekiştirebilir; bu, 288 bağımsız bilgi veya müfredat maddesi iddiası değildir.

| Ders | Son paketler | Eklenen etkinlik / klasik |
| --- | --- | --- |
| Türkiye’nin İdari Yapısı | Meslek kuruluşları; DDK/MGK/Danıştay/Sayıştay; mülki kuruluş/sınır/genel emir; düzenleyici kurum görevleri | 96 / 36 |
| Türkiye’de Mahalli İdareler | Borç stoku ve yıllık iç borçlanma eşiği; köylere hizmet götürme birliği; meclis yeter sayıları/encümen | 72 / 27 |
| İdare Hukuku | 4734 başvurularında merci, süre ve karar türü | 24 / 9 |
| Ekonomi | Vergi/ithalatlı gelir modeli; tam reel getiri ve beklenen/gerçekleşmiş enflasyon | 48 / 18 |
| Atatürk İlkeleri ve İnkılap Tarihi | Lozan takvimi, diplomatik sonuçlar ve mübadele belgesi ayrımı | 24 / 9 |
| Türkiye’nin Sosyo-Ekonomik Yapısı | Tarihli 2025 GSYH/işgücü göstergeleri; yüzde puan ve payda karşılaştırması | 24 / 9 |

Kaynak kodu: `apps/admin/src/content/final-batch/`. Sabit hazırlanmış envanter: `apps/admin/src/content/productionClosure.ts`. Envanter, 87 paket/3374 tarihsel etkinlik kimliği ve paket sayılarının yanlışlıkla genişletilmesine karşı test edilir; canlı kullanıcı düzenlemelerini, arşivlemeyi veya yedek geri yüklemeyi engellemez.

## Ortak kütüphaneye kurulum sonucu

`scripts/install-source-expansion.mjs` son partiyi panelin mevcut yerel servisi üzerinden **beklenen revizyon815 → kaydedilen revizyon816** ile ekledi. Önceki76 çalışma alanı yazma sonrasında birebir karşılaştırılıp korundu; seçili alan değiştirilmedi. Yeni288 kayıt taslaktır. Eski onaylar, metin/seçenek değişiklikleri, notlar ve arşivler yeniden üretilmedi veya sıfırlanmadı. İkinci çalıştırma hiçbir paket eklemeden, kayıtları değiştirmeden çıktı.

Yazma öncesi ortak kütüphanenin geri alınabilir anlık görüntüsü:
`.local/admin-library/backups/previous-dea700245e18c6d4732685a2ac305f1127fbdb0402183a590b0441714109ec02.json`.

Revizyon816 ölçümü:

| Ders | Aktif etkinlik | Klasik soru | Onaylı | Taslak |
| --- | ---: | ---: | ---: | ---: |
| Anayasa Hukuku | 574 | 195 | 314 | 260 |
| İdare Hukuku | 613 | 190 | 60 | 553 |
| Türkiye’nin İdari Yapısı | 222 | 72 | 36 | 186 |
| Türkiye’de Mahalli İdareler | 318 | 83 | 156 | 162 |
| Ekonomi | 575 | 190 | 228 | 347 |
| Atatürk İlkeleri ve İnkılap Tarihi | 402 | 109 | 173 | 229 |
| Türkiye’nin Sosyo-Ekonomik Yapısı | 301 | 74 | 164 | 137 |
| Demokratikleşme ve İnsan Hakları | 316 | 121 | 0 | 316 |
| **Toplam** | **3321** | **1034** | **1131** | **2190** |

53 arşivlenmiş kayıt vardır. Hazırlanmış katalogdaki3374 tarihsel etkinlik, aktif/onaylı/mobil sayısıyla aynı değildir. Kullanıcı kontrolü sürdükçe canlı sayılar değişebilir; tablo kapanış anının ölçümüdür.

Mobil paket değişmedi: **v2 /1129 içerik**. Gövde bütünlük özeti:
`9a68c3940d1de75f46bd0466f388f1e4aae99ffb96c24f863bccd0908c61173a`.
Dosyanın tamamının SHA-256 özeti:
`e5bfa1d41339917a2527a1d5ca85b970a9de8d65bf4cee275d628c137024cbb4`.
Son partinin eklenmesi mobil içerik yayını veya Store yayını değildir. Bankadaki1131 onay ile mobildeki1129 içerik farkı da bu işlemde otomatik yayımlanmadı.

## Kaynak kullanımı ve sınırlar

Verilen PDF’lerin seçilmiş bölümleriyle birincil kaynaklar karşılaştırıldı. Önceki partilerde altı PDF için oluşturulmuş inceleme kayıtları korunur; bu son turda bütün PDF’lerin bütün sayfaları yeniden okunmuş gibi gösterilmez.

- `1062935086-I-dare-Hukuku-2026.pdf`: fiziksel106–109,120–123,126–129,142–147 sayfalardaki seçilmiş konu anlatımları kullanıldı. Kurum adları, eski kamu şirketi örnekleri ve yetki genellemeleri aynen aktarılmadı. Meclis yeter sayı örnekleri özgün sayılarla hesaplandı.
- `İNKILAP-TARİHİ-VE-ATATÜRK-İLKELERİ.pdf`: fiziksel45–48 incelendi;46 görsel olarak da kontrol edildi. Adalar, Patrikhane ve mübadele hakkında aşırı genellemeler yeni sorulara taşınmadı.49–52 okundu, fakat bu kesitteki hatalı parti tarihleri ve tartışmalı nedensellik ifadeleri bu son paketin dayanağı yapılmadı.
- Yereldeki resmi Anayasa kopyası `.local/source-review-20261013c/2709.pdf`: seçilmiş108,118,135,155,160 hükümleri incelendi. [CSGB Anayasa kopyası](https://www.csgb.gov.tr/Media/smle4xok/t%C3%BCrkiye-cumhuriyeti-anayasas%C4%B1.pdf).
- [5442 metni](https://develi.meb.gov.tr/meb_iys_dosyalar/2024_01/12192631_5442ilidaresikanunu.pdf): m.2–4,9 seçilmiş hükümleri; eski bakanlık unvanlarının tamamı veya güncel atama şartları kapsam iddiası yok.
- [5355 metni](https://www.gabb.gov.tr/uploads/dokumanlar/mevzuatlar/1.5.5355_mahalli_idare_birlikleri_kanunu.pdf): m.18 özel birlik yapısı ve tahsisli kaynak. İl özel idaresinin bulunmadığı büyükşehir yapıları bu sorularda varmış gibi kullanılmadı.
- [Belediye borçlanma raporu](https://www.eskisehir.bel.tr/dosyalar/meclis_gundem/2025/komisyon-5.pdf): ilk sayfadaki m.68/d–e alıntısı. [Yerel Yönetimler Genel Müdürlüğü rehberindeki borçlanma açıklaması](https://webdosya.csb.gov.tr/db/yerelyonetimler/icerikler/1-belediye-baskanlari-rehberi-20251201124341.pdf) erişilebilir resmi indeks kesitiyle ayrıca karşılaştırıldı; rehberin bütün PDF’sine doğrudan erişim tamamlanmış gibi gösterilmez. Güncel gerçek yeniden değerleme oranı ezber sorusu yok; 360 milyonluk artırılmış gelir açık varsayımdır.
- Kurum işlevleri: [SPK](https://www.spk.gov.tr/hakkimizda/gorev-yetki-ve-sorumluluklar), [BDDK SSS107](https://www.bddk.gov.tr/Sss/Liste/107), [Rekabet Kurumu](https://haber.rekabet.gov.tr/haber/rekabet-ihlallerine-yonelik-idari-para-cezalarini-aciklayan-kilavuz-rekabet-kurumunun-internet-sitesinde-yayimlandi), [KVKK kurum görevleri](https://www.kvkk.gov.tr/SharedFolderServer/CMSFiles/062384e3-d18c-4c38-b108-3a7a2a28e849.pdf). Güncel başkan adları/üye listeleri kullanılmadı.
- [19 Ağustos 2026 tarihli KİK kararı](https://ekap.kik.gov.tr/EKAP/Vatandas/KurulKararGoster.aspx?KararId=63764bb7dbaaa2cea2d7e8debf7d94fd02b7811f65ad3b6534ab6054ed9355e4): aktarılan4734 m.54–57 hükümleri. Gerçek şirketlerin ihale olayı kopyalanmadı; ilan/doküman özel süreleri genel sorulara dahil edilmedi.
- [TCMB reel faiz formülü](https://www.tcmb.gov.tr/wps/wcm/connect/06084069-3751-44a3-ba98-fc5a65b908ba/Enflasyon_FiyatIstikrari.pdf?MOD=AJPERES), [harcama-gelir modeli](https://openstax.org/books/principles-macroeconomics-3e/pages/b-the-expenditure-output-model): özgün varsayımsal sayılar; yaklaşık fark ile tam oran, götürü vergi ile oransal vergi ve model koşulları ayrıldı.
- Lozan: [Dışişleri belge listesi](https://www.mfa.gov.tr/treaty-with-turkey-and-other-instruments-signed-at-lausanne.en.mfa), [siyasi hükümler m.3,14,28](https://www.mfa.gov.tr/lausanne-peace-treaty-part-i_-political-clauses.en.mfa), [mali hükümler m.46,59](https://www.mfa.gov.tr/lausanne-peace-treaty-part-ii_-financial-clauses.en.mfa), [mübadele sözleşmesi m.1–2](https://www.mfa.gov.tr/lausanne-peace-treaty-vi_-convention-concerning-the-exchange-of-greek-and-turkish-populations-signed-at-lausanne_.en.mfa), ATAM kronolojisi ve [Batı Trakya incelemesi](https://atam.gov.tr/kitaplar/bati-trakya-meselesi/). Hukuki belge ve tarihsel uygulama tek olay yapılmadı.
- [TÜİK58198](https://veriportali.tuik.gov.tr/Bulten/Index?dil=1&p=Y%C4%B1ll%C4%B1k-Gayrisafi-Yurt-%C4%B0%C3%A7i-Has%C4%B1la-2025-58198) ve [TÜİK57996](https://veriportali.tuik.gov.tr/Bulten/Index?dil=1&p=57996): 2025 referansı ile2026 yayın tarihi açık. Cari değer ile hacim büyümesi ve istihdam/katılım/işsizlik göstergeleri ayrıldı. Varsayımsal payda alıştırmaları gerçek Türkiye verisi sayılmadı.

Bu kapanış **bütün ayrıntılı müfredatın eksiksizliği, her alt konuda/modda yüzlerce soru, anlamsal tekrar yokluğu veya uzman doğruluk onayı garantisi değildir**. Kapsam notları `source-completion-matrix-2026-10-13.md` içinde saklıdır; artık yeni üretim görevi değildir. Ürün iddiası ve yayın kapsamı, mevcut onaylı havuza göre belirlenir.

## Doğrulama

- Tam admin seti246/246 geçti. Windows kısıtlı ortamındaki atomik dosya yeniden adlandırma testi izinli ortamda yeniden çalıştırıldı; test gevşetilmedi.
- Son parti testleri seçenek sayısı/tek anahtar, üç seviye, altı yöntem, kaynak kesiti, kimlik/kök tekilliği, bütün katalogla teknik çakışma ve yeniden açmada insan kararlarının korunmasını kapsar. Ekonomik ve yeter sayı hesapları bağımsız formüllerle kontrol edildi.
- Sonradan eklenen yerel PDF bağlantısı kontrolü, yalnız kayıtlı kesin dosya kimliğini ve fiziksel sayfayı açar; keyfi yerel/harici dosya yoluna izin vermez. İçerik kararlarını değiştirmez. Bu değişiklik sonrasında son parti + PDF bağlantısı testleri13/13 geçti ve derleme tekrar başarılı oldu.
- TypeScript/Vite derlemesi başarılı; büyük paket parçası uyarısı sürüyor. Bu performans uyarısı soru üretimini yeniden açma gerekçesi değildir.
- Kurulum sonrası kaynak bankası denetiminde2192 kaynaklı etkinlik kurulu, teknik engel0. Bu, taslakların insan kaynak kontrolünden geçtiği anlamına gelmez.
- Mobil içerik dosyası ve yayın kaydı değişmedi. Yeni Flutter/iOS/Store derlemesi yapılmadı; bu tur içerik ve kapanış çalışmasıdır.

## Bundan sonraki iş

1. Panelde mevcut kontrol kuyruğuna devam et. Son paketler konu/paket seçiminde **Son üretim partisi — editör kontrolü bekliyor** alt başlığıyla bulunur. Panel eski sayıda kalmışsa kaydedilmemiş notunu önce kaydet, sonra sayfayı yenile. Mevcut filtreler korunur; gerekirse kurs/paket/durum filtresini aç.
2. Önce İnsan Hakları gibi mobilde henüz onaylı içeriği olmayan derslerin **mevcut taslaklarını** kontrol et. İdari yapı ve mahalli idarelerdeki son paketler de sırada. Yanlış/tekrar olanı aynı kimlikte düzelt veya arşivle; yeni soru üretme.
3. Kullanıcının açık yayın kararıyla yalnız onaylıları yeni mobil sürüme aktar; seviye/mod erişimi ve deneme havuzunu yayımlanan gerçek içerikle test et. Onaysızları kotayı tamamlamak için ekleme.
4. Mağaza hazırlığına geç: gerçek uygulama kimliği ve imza, gizlilik/kullanım hakları, ödeme kararı, iOS ve gerçek cihaz kabulü. Mevcut Android yapılandırmasındaki örnek kimlik/debug imza ve onaylanmamış deneme alt konu dağılımı ayrıca ele alınmalı.

**Üretim tamamlandı ve kapandı. Bundan sonra yeni üretim değil, editoryal kontrol, düzeltme, yayın ve uygulama/mağaza hazırlığı yapılacak.**

# Konu kapsamını genişletme — Parti 05

Tarih: 11 Ekim 2026. Kullanıcının seçtiği üçüncü adım uygulanmıştır: içerik üretirken eksik başlıkları genişletmek. Mobil aktarım hattı ve kullanıcıyla küçük parti incelemesi bu turda yapılmadı. Hiçbir kayıt kendiliğinden onaylanmadı veya yayımlanmadı.

## Yeni içerik ve doğru sayım

Üç ayrı pakette 60'ar, toplam 180 özgün öğretim taslağı eklendi. Her pakette 10 çoktan seçmeli, 10 doğru/yanlış, 10 seçenekli boşluk, 10 bilgi kartı, 10 Önce Hatırla ve 10 Karar Pusulası var. Çoktan seçmeli ve Pusula beş seçenekli; boşluklar dört seçeneklidir. Altı modda tekrar, 60 ayrı bilgi veya 60 ayrı klasik sınav sorusu anlamına gelmez. Kayıtlar sınırlı kazanımları farklı yöntemlerle pekiştirir.

| Ders | Yeni konu | Yeni etkinlik | Dersin toplamı | Ders içinde mod başına |
| --- | --- | ---: | ---: | ---: |
| Ekonomi | Millî gelir ve üretimin ölçülmesi | 60 | 180 | 30 |
| Atatürk İlkeleri ve İnkılap Tarihi | Millî Mücadele: Batı Cephesi | 60 | 180 | 30 |
| Türkiye’nin Sosyo-Ekonomik Yapısı | Kentleşme ve kalkınma yaklaşımı | 60 | 180 | 30 |

Hazırlanmış bankanın toplamı 942 + 180 = **1122**, mod başına **187** etkinliktir. Alternatif 40 dil revizyonu, eski 25 pilot ve Anayasa/insan hakları ortak kapsamı tekrar sayılmaz. Bu sayılar statik üretim bankasına aittir; kullanıcının yerel kütüphanesine yüklediği, onayladığı veya mobilde yayımladığı sayılar değildir.

## Millî gelir

Dosya: `apps/admin/src/content/national-income.ts`. Paket: `national-income-20261011-01`.

GSYH’nin ekonomik bölge/dönem esası; üretim değeri eksi ara tüketim; ürün vergileri eksi ürün sübvansiyonları; üç ölçüm yöntemi; takas ve stok üretimi; harcama hesabı; nominal–reel ayrımı; hacim serilerindeki toplamsal olmama; deflatör ve kişi başına hasıla kapsanır.

11 Ekim'de [TÜİK Ana Revizyon 2025 yöntem belgesinin](https://www.tuik.gov.tr/indir/revizyon/Ana_Revizyon2025_5.pdf) basılı s.7, 13, 30–31 metinleri okundu. PDF görsel sayfa kontrolü tamamlanamadı. [TCMB Terimler Sözlüğü](https://www.tcmb.gov.tr/wps/wcm/connect/TR/TCMB%2BTR/Main%2BMenu/Banka%2BHakkinda/Egitim-Akademik/Terimler%2BSozlugu/) içindeki GSYİH ve deflatör tanımları kullanıldı; bütün sözlük okunmuş sayılmaz.

Kişi başına hesapta **yıl ortası yerleşik nüfus**, yıl sonu kayıtlı nüfustan ayrılır. Net ürün vergisi bütün vergi türleriyle özdeş değildir. Harcama örneklerinde I stok değişimi dahil toplam gayrisafi sermaye oluşumudur; X/M mal ve hizmettir. Sabit bazlı tek ürün hesabı öğretim modelidir, TÜİK’in zincirleme yöntemi olarak sunulmaz. Zincirlenmiş hacim bileşenlerinin her durumda toplanabileceği öğretilmez. Sayılar varsayımsaldır; güncel Türkiye gerçekleşmesi veya ileri makro model sorusu yoktur.

## Batı Cephesi

Dosya: `apps/admin/src/content/western-front.ts`. Paket: `western-front-20261011-01`.

İnönü muharebeleri; Kütahya–Eskişehir sonrasında Sakarya doğusuna çekilme; ilk Başkomutanlık yetkisi; Tekâlif-i Milliye; Sakarya; Gazi/Mareşal; Büyük Taarruz ve Kocatepe komuta görevleri; 30 Ağustos ve Eylül takip sırası kapsanır.

[MSB Millî Mücadele Dönemi](https://ata.msb.gov.tr/Sayfa/SayfaGoster/milli-mucadele-donemi) sayfasının ilgili kesitleri okundu. [KTB 1921 kronolojisindeki](https://www.ktb.gov.tr/TR-96328/1921.html) ilk Başkomutanlık ve Tekâlif kayıtlarıyla seçilmiş karşılaştırma yapıldı. İlk yetki 5 Ağustos 1921'de üç aylıktır; sonraki uzatmalar ve 19 Eylül unvan/rütbe kararıyla karıştırılmaz. Birinci İnönü bitişi ve Kütahya–Eskişehir başlangıcındaki kaynakların harekât evresi/gün farklarından soru üretilmedi. Önceki diplomasi taslakları yeni içerik diye sayılmadı.

Bütün cepheler, savaşlar ve Cumhuriyet inkılapları tamamlanmış değildir. Tekâlif emirlerinin her birinin oranı/usulü bu partide sınanmaz. Gerçek sınav soruları veya uzun kaynak ifadeleri kopyalanmadı; özgün nesnel soru kökleri ve kısa editoryal özetler yazıldı. Bu, ÖSYM eşdeğerliği veya ölçülmüş sınav zorluğu garantisi değildir.

## Kentleşme ve kalkınma

Dosya: `apps/admin/src/content/urban-development.ts`. Paket: `urban-development-20261011-01`.

İlk 30 etkinlik kent-kır, diğer 30 kalkınma kapsamındadır; kaynak haritasındaki t01/t02 başlıklarında ortak paket iki kere 60 diye sayılmaz.

[TÜİK Kent-Kır 2022 / 49755](https://veriportali.tuik.gov.tr/Bulten/Index?dil=1&p=Kent-Kir-Nufus-Istatistikleri2022-49755) resmî indeksindeki yöntem açıklamaları okundu. Üç sınıf, DEGURBA, MAKS/ADNKS, mahalle/köy ve 1 km² grid ayrımı ile eşikler kullanıldı. **Yoğun kent: kent merkezi gridlerinde en az %50; kır: kırsal gridlerde %50’den fazla.** Tam %50'nin anlamı ayrılır. İdari mahalle adı otomatik yoğun kent değildir. Doğrudan metaveri karşılaştırması bekler; 2022 yöntem belgesi güncel Türkiye nüfus payı diye sunulmaz. Nüfus/alan payları ve yoğunluk oranı örnekleri varsayımsaldır.

[Orta Karadeniz Kalkınma Ajansının Ulusal Planlar sayfası](https://oka.gov.tr/planlama/ulusal-planlar) doğrudan okundu. On Birinci/On İkinci Plan dönemleri, On İkinci Planın vizyonu ve sektör bütünleşmesi, 2024–2028 BGUS'un çoklu göstergeli il tipolojisi kullanıldı. SBB tam plan PDF erişimi tamamlanamadığı için yalnız resmî ajans özetleriyle sınırlı üretim yapıldı. Tam plan bölümleri/sayfaları incelenmiş sayılmaz. BGUS'un dokuz kategorisi kent-kırın üç sınıfıyla özdeş değildir. Plan hedefi gerçekleşme değildir; örnek sonuç ve hedefler varsayımsaldır.

## Panelden erişim ve koruma

Mevcut paneli yenile. Genel bakış veya konu kütüphanesindeki **Ekonomi · Millî gelir**, **Tarih · Batı Cephesi**, **Sosyoekonomik yapı · Kentleşme ve kalkınma** kartlarından taslakları aç. İlk açılış ayrı alt konu oluşturur; eski kayıtlar korunur. Tekrar açmak kullanıcının düzenleme, onay, silme veya arşiv kararlarını sıfırlamaz. Yedek indirmek tek başına kütüphaneye kurulum yapmaz. Tarayıcıya bu turda otomatik veri yüklenmedi.

Her etkinliğin kazanımı, bölüm dayanağı, kaynak URL'si, erişim tarihi ve açıklaması bulunur. Başlangıç durumu **taslak**tır. Kaynak özeti bire bir belge kopyası değildir. Tek doğru cevap, anlamca tekrar, çeldirici inandırıcılığı, dil ve önerilen zorluk editör incelemesi bekler. Teknik testler içerik uzmanı değerlendirmesinin yerine geçmez.

## Kalan kapsam ve takip sırası

Teknik doğrulama: admin testlerinin **148/148**'i geçti; TypeScript ve Vite üretim derlemesi başarılı. Yeni paketler için kaynak eşleşmesi, seçenek sayısı/tek doğru anahtar, mod dağılımı, hedef hücreleri, yedek dönüşümü ve tekrar açmada veri koruması kontrol edildi. Toplam 1122 kayıtta kimlik ve normalize edilmiş bire bir soru kökü tekrarı yok; anlamca tekrar denetimi bununla eşdeğer değildir. Sayısal örnekler, kent-kır eşik eşitliği ve seçilmiş tarih ilişkileri ayrıca test edildi. Vite'ın 500 kB üzeri parça uyarısı sürüyor; derlemeyi engellemiyor.

Bu parti üçüncü adımın bir üretim dilimini tamamlar; tüm ders kapsamını tamamlamaz. Ekonomide esneklik, tüketici/üretici kuramı ve ileri makro modeller; tarihte diğer cepheler, Cumhuriyet inkılapları ve sonraki dış politika; sosyoekonomik yapıda sektör verileri, tam plan politika bölümleri ve diğer güncel göstergeler hâlâ açıktır. İdare/hukuk ve insan haklarının diğer başlıkları da ayrı kaynak çalışması gerektirir.

Kullanıcının istediği takip sırası korunur: **1. onaylı içerik–mobil aktarım hattı; 2. küçük parti ortak editör incelemesi.** Bu iki adım sonraki çalışma olarak bırakılmıştır; bu turda sahte onay, otomatik yayın veya kapsam dışı mobil değişiklik yapılmamıştır.

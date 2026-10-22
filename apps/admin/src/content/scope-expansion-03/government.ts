import {pack,section,adminPdf} from './shared.ts';
const cbk='https://ms.hmb.gov.tr/uploads/sites/23/2025/04/19.5.1-dcc18200bebc2b3b.pdf';
const constitution='https://www.csgb.gov.tr/Media/smle4xok/t%C3%BCrkiye-cumhuriyeti-anayasas%C4%B1.pdf';
export const centralSpec=pack('central','Türkiye’nin İdari Yapısı','Cumhurbaşkanlığı merkez teşkilatı ve görev ayrımları',adminPdf,cbk,{
 a:section('PDF s.89–91; 1 sayılı CBK m.2, 4/A, 5–6','Makam, özel kalem ve genel sekreter işlevlerini ayırır.','Özel Kalem makam yazışmaları, program/protokol işlevleriyle; Genel Sekreter en üst amirlik ve koordinasyonla ilişkilidir. İdari İşler Başkanlığı adı 174 sayılı 2024 değişikliğiyle Genel Sekreterlik olmuştur. Kurul/organ güncel tam sayısı bu kesitte sorulmaz.',cbk),
 b:section('PDF s.91–94; 1 sayılı CBK m.7–10','Hukuk, personel, güvenlik ve mali hizmetleri eşleştirir.','Hukuk ve Mevzuat: kanun/yayım/iptal davası hazırlığı; Personel ve Prensipler: atama/özlük/teşkilat koordinasyonu; Güvenlik İşleri: güvenlik politikası koordinasyonu; Destek ve Mali Hizmetler: satın alma/bilişim/evrak işlevleri. Hazırlık birimi nihai karar makamıyla aynı değildir.',cbk),
 c:section('PDF s.94–96; 1 sayılı CBK m.10/A','Koruma hizmeti ile güvenlik politikası koordinasyonunu ayırır.','Koruma Hizmetleri fiziki/teknik koruma tertipleriyle ilişkilidir. Güvenlik politikası koordinasyonu başka görev kümesidir. Birime ait hazırlık görevinden kanun çıkarma veya yargısal iptal yetkisi doğmaz.',cbk),
}, {
 quiz:[
 [1,'a','Cumhurbaşkanının program, tören ve makam yazışmaları öncelikle hangi birimle ilişkilidir?','Özel Kalem Müdürlüğü','m.2 görev kümesidir.',['Personel ve Prensipler Genel Müdürlüğü','Güvenlik İşleri Genel Müdürlüğü','Koruma Hizmetleri Genel Müdürlüğü','Destek ve Mali Hizmetler Genel Müdürlüğü']],
 [1,'a','174 sayılı 2024 değişikliğinde İdari İşler Başkanlığı hangi ada dönüşmüştür?','Cumhurbaşkanlığı Genel Sekreterliği','Tarihsel ad değişikliği sorusudur.',['TBMM Genel Sekreterliği','MGK Genel Sekreterliği','Bakanlık Müsteşarlığı','Danıştay Başkanlığı']],
 [1,'b','Mevzuat taslağı ve kanun yayım hazırlıkları hangi birimin görev kümesindedir?','Hukuk ve Mevzuat Genel Müdürlüğü','Hazırlık ile nihai yetki ayrılır.',['Koruma Hizmetleri Genel Müdürlüğü','Güvenlik İşleri Genel Müdürlüğü','Destek ve Mali Hizmetler Genel Müdürlüğü','Özel Kalem Müdürlüğü']],
 [2,'b','Atama/vekâlet ve personel rejimi koordinasyonu hangi birimle ilişkilidir?','Personel ve Prensipler Genel Müdürlüğü','m.8 görevleridir.',['Koruma Hizmetleri Genel Müdürlüğü','Özel Kalem Müdürlüğü','Güvenlik İşleri Genel Müdürlüğü','Hukuk ve Mevzuat Genel Müdürlüğü']],
 [2,'b','Merkez yerleşkesinin satın alma, bakım ve bilişim altyapısı hangi görev kümesine girer?','Destek ve Mali Hizmetler','m.10 idari destek işlevidir.',['Sadece anayasa yargısı','Sadece güvenlik politikası','Sadece siyasi parti mali denetimi','Sadece dış temsil görevi']],
 [2,'c','Fiziki/teknik koruma tedbiri ile güvenlik politikası koordinasyonu için hangisi doğrudur?','Farklı görev kümeleri olarak ayrılmalıdır','Koruma ve politika koordinasyonu özdeş değildir.',['Her ikisi yargısal iptal görevidir','Her ikisi kanun teklifini kabul eder','Her ikisi TBMM bütçesini onaylar','Her ikisi yalnız dış temsil görevidir']],
 [2,'a','Genel Sekreterin genel sekreterlik birimlerinin işlem ve hesaplarını denetlemesi hangi role ilişkindir?','En üst amirlik ve idari koordinasyon','Yargısal hüküm değildir.',['Anayasa Mahkemesi üyeliği','Vergi mahkemesi hâkimliği','Milletvekili seçimi','İl genel meclisi başkanlığı']],
 [3,'b','Bir birim iptal davası hazırlığı yapıyor. Hangi sonuç buradan çıkarılamaz?','Kanunu yargısal kararla iptal etme yetkisi bulunduğu','Hazırlık görevinden mahkeme yetkisi doğmaz.',['Hukuki hazırlık görevi yürüttüğü','Taslak ve belge değerlendirmesi yaptığı','Görevin nihai karar makamından ayrılabildiği','Mevzuat incelemesiyle ilişkili olduğu']],
 [3,'b','I. Atama işleri personel/prensipler kümesidir. II. Satın alma mali destek kümesidir. III. Koruma tedbiri kanun çıkarma yetkisidir. Hangileri doğrudur?','I ve II','Üçüncü önerme görevden yasama yetkisi çıkarır.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 [3,'a','Eski teşkilat şemasını güncel kabul ederek bütün birimleri ezberletmekte hangi risk vardır?','Ad ve görev değişikliklerinin kaynak tarihine göre kontrol edilmemesi','Kesit okuması tam güncel organ listesi değildir.',['Mevzuat tarihlerinin hiçbir önemi olmaması','Bütün eski adların kanunen aynı kalması','Her birimin yargı organı olması','Bütün şemaların aynı yetkiyi vermesi']],
 ],trueFalse:[
 [1,'b','Kanun yayım hazırlığı ile kanunu kabul etme yetkisi aynı değildir.','true','Görev ve nihai makam ayrılır.'],
 [2,'c','Koruma tedbirleri ile güvenlik politikası koordinasyonu tek ve özdeş görevdir.','false','Birim görevleri farklıdır.'],
 [3,'a','Tarihsel bir şema, değişiklik araştırılmadan bugünkü tüm teşkilatın kesin listesi sayılamaz.','true','Kaynak tarihi ve güncelleme önemlidir.'],
 ],fillBlank:[
 [1,'a','174 sayılı 2024 değişikliği sonrası ilgili üst teşkilat adı Genel ___ olmuştur.','Sekreterlik','İdari İşler Başkanlığı adından ayrılır.',['Müdürlük','Meclis','Encümen']],
 [2,'b','Atama ve özlük koordinasyonu Personel ve ___ Genel Müdürlüğü görev kümesidir.','Prensipler','m.8 adı ve görev bağıdır.',['Koruma','Vergi','Yargı']],
 [3,'b','İptal davası hazırlık görevi, yargısal iptal ___ ile özdeş değildir.','yetkisi','Nihai makam farklıdır.',['hazırlığı','evrakı','takvimi']],
 ],flashcard:[
 [1,'a','Kart: Makam ve koordinasyon','Özel Kalem makam hizmetleri; Genel Sekreterlik üst idari koordinasyon.','İşlevler ayrıdır.'],
 [2,'b','Kart: Dört görev kümesi','Hukuk, personel, güvenlik koordinasyonu ve mali destek.','Nihai karar makamını ayrıca sor.'],
 [3,'c','Kart: Koruma ve politika','Fiziki koruma ile güvenlik politikası koordinasyonu aynı iş değildir.','Yetki şişirilmez.'],
 ],recall:[
 [1,'b','Kanun yayım hazırlığı ile atama koordinasyonunu birimlerine yerleştir.','Hukuk ve Mevzuat; Personel ve Prensipler.','Görev kümeleri ayrıdır.'],
 [2,'c','Koruma Hizmetlerini neden mahkeme gibi tanımlamamalıyız?','Koruma tertibi görevi yargısal hüküm yetkisi vermez.','İdari ve yargısal işlev ayrılır.'],
 [3,'a','2024 öncesi şemada hangi ad değişikliğini kontrol edersin?','İdari İşler Başkanlığı yerine Genel Sekreterlik değişikliğini.','Diğer değişiklikler de ayrıca kontrol edilir.'],
 ],compass:[
 [1,'b','Personel atama hazırlığı dosyasını görev kümesine yerleştir.','Personel ve Prensipler','Atama koordinasyonu işlevidir.',['Koruma Hizmetleri','Güvenlik İşleri','Özel Kalem programı','Yargısal temyiz']],
 [2,'c','Koruma planı ile güvenlik politikası raporu aynı iş sanılmış. Ne yaparsın?','Koruma tertibi ve politika koordinasyonunu ayırmak','Birim işlevi esas alınır.',['İkisini kanun kabulü saymak','İkisini mahkeme hükmü saymak','İkisini seçim kararı saymak','İkisini bütçe kanunu saymak']],
 [3,'b','Hukuki hazırlık birimi kendini iptal makamı gibi gösteriyor. Hangi ayrımı uygularsın?','Hazırlık görevi ile nihai yargısal yetkiyi ayırmak','Görevden başka yetki türetilmez.',['Her hazırlığı kesin hüküm saymak','Kanunu genelgeye eşitlemek','Atamayı halkoylamasına eşitlemek','Kaynak tarihini önemsiz saymak']],
 ]});

export const regionalSpec=pack('regional','Türkiye’nin İdari Yapısı','Bakanlık, taşra, bölge ve merkez ilişkileri',adminPdf,constitution,{
 a:section('Anayasa m.126; PDF s.106–111','Bölge örgütü ile yerel tüzel kişiliği ayırır.','Birden çok ili kapsayan merkezî teşkilat verim/uyum amacıyla kurulabilir; görev ve yetkileri kanunla düzenlenir. İllerin idaresi yetki genişliğine dayanır. Bakanlık taşra birimi sırf farklı şehirde bulunduğu için mahallî idare olmaz.',constitution),
 b:section('PDF s.100–101 · Bakan/bakan yardımcısı','Bakanlık hesap verme ve yardımcılık ilişkisini ayırır.','Bakan bakanlığın en üst amiri ve Cumhurbaşkanına karşı sorumludur; merkez/taşra/yurtdışı görevlerinin koordinasyonunu yürütür. Bakan yardımcısı bakanın emrinde ve yardımcısıdır; ayrı bağımsız bakanlık değildir.',cbk),
 c:section('PDF s.107–111 · Mülki idare ilişkileri','Vali/kaymakam emir, iletişim ve yardım yollarını uygular.','Kaymakam ilçe işlerinde valiyle iletişim kurar; olağanüstü hâlde bakanlıklarla iletişimi valiye bildirir. İlçede önlenemeyen ani olayda valiye bilgi ve yardım talebi esastır. Genel emir yetkisiyle bütün kanuni yetkileri sınırsız devralma karıştırılmaz.',constitution),
}, {
 quiz:[
 [1,'a','Bakanlığın farklı illerde hizmet birimleri bulunması hangi örgütlenme biçimine örnektir?','Merkezî idarenin taşra teşkilatı','Yer değiştirmek tüzel kişilik yaratmaz.',['Mahallî idare birliği','Özel hukuk şirketi','Yargı çevresi','Siyasi parti teşkilatı']],
 [1,'b','Bakan yardımcısının bakanla ilişkisi hangisidir?','Bakanın emrinde ve yardımcısıdır','Bağımsız bakanlık olarak görülmez.',['Bakandan bağımsız ayrı bakanlıktır','Bakanın yargısal amiridir','Bakanı halkoyuyla görevden alır','Bakanın seçim kuruludur']],
 [1,'a','Birden çok ili kapsayan merkezî teşkilatın m.126’daki amacı hangisidir?','Kamu hizmetinde verim ve uyum','Yerel bağımsız devlet kurmak değildir.',['İlçeleri yargı organına dönüştürmek','Bütün illeri şirket saymak','Merkezî idareyi kaldırmak','Bütün yerel seçimleri iptal etmek']],
 [2,'a','Bölgesel merkezî teşkilatın görev ve yetkileri anayasal olarak nasıl düzenlenir?','Kanunla','m.126’nın açık çerçevesidir.',['Yalnız şirket sözleşmesiyle','Yalnız sözlü talimatla','Yalnız bölge halkının ankete cevabıyla','Yalnız özel kişi kararıyla']],
 [2,'c','Kaymakam olağanüstü durumda bakanlıkla doğrudan iletişim kuruyor. İlişki kuralında hangi adım vardır?','Valiye bu iletişimden bilgi vermek','Olağan yol ve istisna birlikte incelenir.',['Valiliği kesin olarak kaldırmak','İlçeyi bağımsız tüzel devlet saymak','Meclis üyeliği kazanmak','Bütün mahkeme yetkisini üstlenmek']],
 [2,'b','Bakanın merkez ve taşra hizmetlerini koordine etmesi neden yalnız merkez binasını yönetmekle aynı değildir?','Görev alanı merkez dışındaki teşkilat faaliyetlerini de kapsar','Teşkilat kapsamı coğrafi bina değildir.',['Bütün taşra birimleri yargı organıdır','Bütün taşra işleri özel hizmettir','Bakan yalnız seçilmiş belediye başkanıdır','Bakanlıkta mevzuat uygulanmaz']],
 [2,'a','Merkezî bölge birimi ile mahallî idareyi ayırmak için öncelikle hangi ölçüt incelenir?','Hukuki kuruluş, tüzel kişilik ve görev rejimi','Yalnız hizmet alanının genişliği yeterli değildir.',['Yalnız bina büyüklüğü','Yalnız şehir uzaklığı','Yalnız görevli yaşı','Yalnız tabela rengi']],
 [3,'c','İlçedeki ani olay emrindeki kollukla önlenemiyor. Verilen mülki ilişki açısından uygun yol hangisidir?','Hemen valiye bilgi verip yardım istemek','Kaymakamın tamamen yardımsız olduğu genellemesi yanlıştır.',['Hiçbir makama bilgi vermemek','Kendiliğinden yasama yetkisi kullanmak','Mahkemenin yerine hüküm vermek','Valiliği özel şirket saymak']],
 [3,'a','I. Bölge teşkilatı birden çok ili kapsayabilir. II. Bu durum onu otomatik mahallî idare yapar. III. Görev ve yetki kanunla düzenlenir. Hangileri doğrudur?','I ve III','Coğrafya hukuki kişiliğin tek ölçütü değildir.',['Yalnız I','Yalnız II','II ve III','I, II ve III']],
 [3,'b','Bakanlığın bağlı/ilgili kuruluşları incelenirken hangisi uygun yaklaşımdır?','Her kuruluşun kendi mevzuatındaki kişilik ve yetki rejimini incelemek','Etiket tek başına bütün kuruluşları aynı yapmaz.',['Hepsini zorunlu olarak aynı tüzel kişilik saymak','Hepsini seçilmiş belediye saymak','Hepsini mahkeme kabul etmek','Hepsini görev tanımı olmadan bağımsız saymak']],
 ],trueFalse:[
 [1,'a','Taşra biriminin il dışında bulunması onu kendiliğinden mahallî idare yapmaz.','true','Hukuki rejim belirleyicidir.'],
 [2,'b','Bakan yardımcısı ayrı ve bakandan tamamen bağımsız bir bakanlıktır.','false','Yardımcılık ilişkisi vardır.'],
 [3,'c','Kaymakamın olağanüstü iletişim imkânı, valiye bilgi verme ilişkisinin kaldırılması değildir.','true','İstisna ve sorumluluk birlikte bulunur.'],
 ],fillBlank:[
 [1,'a','Birden çok ili kapsayan merkezî teşkilatta amaç verim ve ___dır.','uyum','m.126 ölçütüdür.',['özel egemenlik','yargısal hüküm','parti üyeliği']],
 [2,'b','Bakan yardımcısı hizmetlerin yürütülmesinden ___ karşı sorumludur.','bakana','Yardımcılık ilişkisi böyledir.',['belediye meclisine','özel şirket yönetimine','yerel seçim kuruluna']],
 [3,'a','Bölge teşkilatının görev ve yetkileri ___ düzenlenir.','kanunla','Anayasal hüküm budur.',['sözlü tercihle','anketle','şirket bildirimiyle']],
 ],flashcard:[
 [1,'a','Kart: Taşra ve yerinden yönetim','Coğrafi uzaklık değil hukuki rejim ayırır.','Her taşra yerel tüzel kişi değildir.'],
 [2,'b','Kart: Bakanlık kapsamı','Merkez, taşra ve ilgili hizmet koordinasyonu.','Sadece merkez binası değildir.'],
 [3,'c','Kart: Olağanüstü iletişim','Bakanlıkla iletişim istisnasında valiye bilgi verme sürer.','İstisna sınırsız bağımsızlık değildir.'],
 ],recall:[
 [1,'a','Bölgesel hizmet örgütü neden otomatik mahallî idare değildir?','Merkezî teşkilat olarak kurulmuş olabilir; kuruluş ve kişilik rejimi incelenir.','Coğrafya tek ölçüt değildir.'],
 [2,'b','Bakan ve yardımcısı arasındaki temel sorumluluk bağını söyle.','Yardımcı bakanın emrinde ve bakana karşı sorumludur.','Ayrı bakanlık değildir.'],
 [3,'c','Önlenemeyen ani ilçe olayı için valiye başvurunun işlevi nedir?','İl düzeyinde koordinasyon ve yardım sağlamak.','Görev ve yardım talebi birlikte sürer.'],
 ],compass:[
 [1,'a','Bakanlık taşra birimi belediye listesine eklenmiş. Ne kontrol edersin?','Merkezî kuruluş ve tüzel kişilik rejimini','Yalnız adres nitelendirme değildir.',['Tabela rengini','Bina yaşını','Personel sayısının tekliğini','Toplantı süresini']],
 [2,'b','Bağlı kuruluşun kişiliği sırf etiketten çıkarılıyor. Nasıl ilerlersin?','Kuruluşun özel mevzuatını incelemek','Aynı etiket farklı rejimler taşıyabilir.',['Bütün etiketleri aynı kişi saymak','Her kuruluşu yargı saymak','Her binayı belediye saymak','Her kurulu özel şirket saymak']],
 [3,'c','İlçede olağanüstü olayda “yardım talebi hiç mümkün değil” yazılmış. Düzeltme nedir?','Valiye bilgi verme ve yardım isteme yolunu ayırmak','Kaynaktaki mutlak genelleme kullanılmaz.',['Kaymakama yasama yetkisi vermek','Valiyle ilişkiyi tamamen silmek','Mahkeme yerine karar vermek','Kolluğu yetkisiz saymak']],
 ]});

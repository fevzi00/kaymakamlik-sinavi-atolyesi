import {pack,section,historyPdf} from './shared.ts';
const url=`Kullanıcı kaynağı: ${historyPdf}`;
export const mondrosSpec=pack('mondros','Atatürk İlkeleri ve İnkılap Tarihi','Mondros, işgaller ve cemiyetlerin işlevi',historyPdf,url,{
 a:section('PDF s.14–15 · Mondros','Ateşkes ile barış ve 7/24 madde ayrımını tanır.','30 Ekim 1918 Mondros bir ateşkestir. m.7 güvenlik tehdidi gerekçesiyle stratejik işgal; m.24 altı doğu vilayetinde karışıklık hâliyle ilişkilidir. Kaynaktaki bütün askerlerin sayısal genellemesi kullanılmaz; terhis ve ulaşım/haberleşme denetimi öne çıkar.',url),
 b:section('PDF s.15–19 · İşgaller ve yerel örgütlenme','İşgal tarihleri, yerel savunma ve birleşme aşamalarını ayırır.','İstanbul’un 13 Kasım 1918 fiilî işgali, 16 Mart 1920 resmî işgal aşamasından ayrılır. İzmir 15 Mayıs 1919’da işgal edildi. Müdafaa-i Hukuk örgütleri yerel direnişi destekledi; Sivas’ta ulusal birlik yapısında birleştirildi.',url),
 c:section('PDF s.17–19 · Yöntem ve amaç','Manda görüşü, basın ve silahlı direnişi ayırır.','İngiliz Muhipleri ve Wilson Prensipleri farklı manda yönelimleriyle ilişkilidir. Basın-yayın savunması ile silahlı direniş aynı yöntem değildir; kuruluşların amaçları tek bir etnik/dinî topluluğa ilişkin genellemeye dönüştürülmez.',url),
}, {
 quiz:[
 [1,'a','Mondros’un belge türü hangi seçenekte doğrudur?','Ateşkes','Nihai barış antlaşması değildir.',['Nihai barış','Anayasa','Seçim bildirisi','Gümrük sözleşmesi']],
 [1,'a','Mondros’un güvenlik tehdidi gerekçesiyle stratejik yerlerin işgaline ilişkin maddesi hangisidir?','7','Altı doğu vilayeti m.24’ten ayrılır.',['3','10','14','24']],
 [1,'b','İzmir’in işgal tarihi hangisidir?','15 Mayıs 1919','İstanbul’un işgal tarihleri farklıdır.',['30 Ekim 1918','13 Kasım 1918','16 Mart 1920','23 Nisan 1920']],
 [2,'a','Mondros m.24’ün özellikle ilişkili olduğu koşul hangisidir?','Altı doğu vilayetinde karışıklık çıkması','m.7’nin genel stratejik güvenlik koşulu değildir.',['Bütün ülkelerde seçim yapılması','Süveyş’in tarafsızlaştırılması','Her siyasi partinin kapatılması','Lozan borcunun ödenmesi']],
 [2,'b','13 Kasım 1918 ve 16 Mart 1920 İstanbul bakımından nasıl ayrılır?','Fiilî işgal — resmî işgal','İki tarihsel aşama ayrı tutulur.',['İkisi de cumhuriyet ilanıdır','İlki Sivas, ikincisi Erzurum kongresidir','İkisi de Lozan imzasıdır','İlki Gümrü, ikincisi Uşi’dir']],
 [2,'c','İngiliz Muhipleri ve Wilson Prensipleri cemiyetleri hangi konuda farklı yönelimlere sahiptir?','İngiliz ve Amerikan mandası görüşleri','İki yabancı himaye yönelimi farklıdır.',['İkisi de yalnız Doğu sınırını çizmiştir','İkisi de yalnız Süveyş harekâtını yürütmüştür','İkisi de aynı 1937 paktını kurmuştur','İkisi de Lozan’ın resmî heyetidir']],
 [2,'b','Yerel savunma örgütlerinin ulusal örgütlenmede birleşmesinin temel sonucu nedir?','Bölgesel çalışmaların ortak örgütsel çerçeveye alınması','Yerel savunma ile ulusal birlik ilişkilendirilir.',['Yerel bütün amaçların yabancı mandaya dönüşmesi','TBMM’nin savaş öncesinde kurulmuş olması','Bütün işgallerin o gün bitmesi','Bütün antlaşmaların kendiliğinden yürürlükten kalkması']],
 [3,'a','Ateşkesin ağır işgal hükümlerinden hangi sonuç otomatik çıkarılamaz?','Nihai barış antlaşmasının da aynı belge olduğu','Belge türleri ayrı tutulur.',['Savunma kapasitesinin sınırlandığı','İşgal için kullanılabilecek hükümler içerdiği','Ulaşım/haberleşme denetiminin önem taşıdığı','Ateşkes sonrası siyasi mücadele bulunduğu']],
 [3,'c','Basın yoluyla kamuoyunu bilgilendirme ile silahlı direniş bakımından hangi ifade doğrudur?','Aynı amaç doğrultusunda farklı mücadele yöntemleri olabilir','Yöntem ile amaç ayrı ölçütlerdir.',['Her basın faaliyeti zorunlu olarak askerî birliktir','Her silahlı birlik yalnız gazete yayımlar','İki yöntem kavramsal olarak tamamen aynı işlemdir','Basın faaliyeti tarih incelemesinin konusu olamaz']],
 [3,'a','I. Mondros ateşkestir. II. m.7 ile m.24 farklı koşullar içerir. III. İzmir işgali ateşkesin imza günündedir. Hangileri doğrudur?','I ve II','İzmir işgali 1919’dadır.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 ],trueFalse:[
 [1,'a','Mondros 30 Ekim 1918 tarihli ateşkestir.','true','Belge ve tarih ayrımıdır.'],
 [2,'b','İstanbul’un fiilî ve resmî işgal aşamaları aynı tarihtir.','false','1918 ve 1920 ayrılır.'],
 [3,'c','Bir örgütün basın yöntemi kullanması her faaliyetinin silahlı birlik olduğu anlamına gelmez.','true','Yöntemlerin kapsamı farklıdır.'],
 ],fillBlank:[
 [1,'a','Altı doğu vilayetine ilişkin Mondros hükmü ___ maddesidir.','24','m.7 ile koşulu farklıdır.',['7','12','18']],
 [2,'b','İstanbul’un resmî işgal aşaması 16 Mart ___ tarihindedir.','1920','Fiilî aşama 1918’dir.',['1918','1919','1923']],
 [3,'c','Manda yönelimi ile basın veya silahlı direniş, sırasıyla amaç ve ___ olarak ayrı incelenir.','yöntem','Aynı kategori değildir.',['nihai barış','vergileme','üye nisabı']],
 ],flashcard:[
 [1,'a','Kart: Mondros belge türü','Ateşkes; nihai barışla aynı belge değil.','30 Ekim 1918.'],
 [2,'b','Kart: İstanbul iki aşama','13 Kasım 1918 fiilî; 16 Mart 1920 resmî işgal.','Tarihler karıştırılmaz.'],
 [3,'c','Kart: Amaç ve yöntem','Ulusal savunma amacı, basın ve direniş gibi farklı yöntemlerle yürütülebilir.','Örgütler tek biçime indirgenmez.'],
 ],recall:[
 [1,'a','Mondros 7 ile 24 için birer ayırt edici ifade ver.','Güvenlik tehdidi-stratejik yer; altı doğu vilayetinde karışıklık.','Koşullar ayrıdır.'],
 [2,'b','Yerel örgütlerden ulusal ortak çerçeveye geçişin işlevini açıkla.','Bölgesel çalışmaların koordinasyonunu ve ortak temsili güçlendirmek.','Bütün işgallerin aniden bitmesi değildir.'],
 [3,'c','Aynı savunma amacı neden iki farklı yöntemle yürütülebilir?','Kamuoyu desteği ve fiilî direnme farklı araçlardır; amaçla yöntem özdeş değildir.','İşlev karşılaştırılır.'],
 ],compass:[
 [1,'a','Mondros nihai barış listesine yazılmış. Nasıl düzeltirsin?','Ateşkes belgeleri altında sınıflandırmak','Belge türü önemlidir.',['Lozan’ın başka adı saymak','Anayasa hükmü saymak','Mali protokol saymak','Seçim kararı saymak']],
 [2,'b','İstanbul işgali için tek tarih yazılmış. Uygun çalışma adımı nedir?','Fiilî ve resmî aşamaları ayırmak','Olayın farklı aşamaları vardır.',['Tarihleri aynı kabul etmek','İzmir tarihini ikisine koymak','İşgali 1936’ya taşımak','Her ikisini cumhuriyet ilanı saymak']],
 [3,'a','m.7 ve m.24 olayları aynı gerekçeyle çözümleniyor. Hangi kontrol gerekir?','Her hükmün coğrafi ve olay koşulunu ayrı incelemek','Genel güvenlik ve altı vilayet ayrılır.',['Yalnız belge başlığını kullanmak','İki maddeyi Lozan maddesi saymak','İmza gününü tek koşul yapmak','Her işgali aynı cephe saymak']],
 ]});

export const eastSouthSpec=pack('east-south','Atatürk İlkeleri ve İnkılap Tarihi','Millî Mücadele’de Doğu ve Güney cepheleri',historyPdf,url,{
 a:section('PDF s.35 · Gümrü','Doğu cephesi ve erken diplomatik sonucu ayırır.','Kâzım Karabekir’in Doğu harekâtı ve 3 Aralık 1920 Gümrü, Ermenistan ile TBMM ilişkisi bağlamındadır. Doğu sınırının bütün aşamaları yalnız Gümrü’ye indirgenmez; sonraki Moskova/Kars ayrı düzenlemelerdir.',url),
 b:section('PDF s.35–36 · Güney direnişi','Yerel direniş ile düzenli ordu cephesini ayırır.','Maraş, Urfa ve Antep mücadelelerinde yerel Kuvayı Milliye direnişi öne çıkar. Maraş ve Urfa kurtuluşu TBMM’nin açılmasından öncedir. Şehirlerin sonraki unvanları savaş gününe geri taşınmaz.',url),
 c:section('PDF s.35–36; 1921 Ankara süreci','Fransa ile anlaşmayı Doğu ve 1926 Musul antlaşmasından ayırır.','20 Ekim 1921 Ankara Antlaşması Fransa ile TBMM arasında, Sakarya sonrasındaki süreçtedir. Güneyde çekiliş ve sınır düzeni vardır; Hatay o tarihte Türkiye sınırları dışında kalmıştır. 1926 Ankara farklı taraf/konudur.',url),
}, {
 quiz:[
 [1,'a','Millî Mücadele Doğu Cephesi komutanlığıyla ilişkilendirilen kişi kimdir?','Kâzım Karabekir','Doğu harekâtı bağlamıdır.',['İsmet İnönü','Refet Bele','Fevzi Çakmak','Rauf Orbay']],
 [1,'a','3 Aralık 1920 Gümrü Antlaşması’nın karşı tarafı hangisidir?','Ermenistan','1921 Fransa anlaşmasından ayrılır.',['Fransa','İngiltere','Yunanistan','İtalya']],
 [1,'c','20 Ekim 1921 Ankara Antlaşması hangi devletle yapılmıştır?','Fransa','1926 Ankara farklıdır.',['İngiltere','Irak','Bulgaristan','Yunanistan']],
 [2,'b','Maraş ve Urfa’nın kurtuluşu TBMM’nin açılışıyla hangi sıradadır?','Açılıştan önce','Kaynaktaki iki şehir ayrımıdır.',['Açılıştan sonra ve Lozan’dan sonra','Cumhuriyet ilanından sonra','Montrö’den sonra','Hatay’ın katılışından sonra']],
 [2,'c','1921 Ankara Antlaşması hangi askerî gelişmenin ardından imzalanmıştır?','Sakarya başarısı','Diplomasi ve cephe kronolojisi ilişkilidir.',['Büyük Taarruz','Çanakkale deniz zaferi','İkinci Balkan Savaşı','Trablusgarp Savaşı']],
 [2,'b','Güney cephesindeki Maraş-Urfa-Antep mücadelelerinde öne çıkan yapı hangisidir?','Yerel direniş ve Kuvayı Milliye','Batıdaki düzenli ordu karşılaştırmasından ayrılır.',['Yalnız yabancı mandanın ordusu','Yalnız deniz filosu','Yalnız anayasa komisyonu','Yalnız ihale komisyonu']],
 [2,'c','Hatay’ın 1921 Ankara Antlaşması sonrasındaki durumu için hangisi doğrudur?','Türkiye sınırları dışında kalmıştır','1939 katılışı bu aşamaya taşınmaz.',['1939 katılışı o gün gerçekleşmiştir','Balkan Antantı üyeliği kazanmıştır','Gümrü’nün karşı tarafı olmuştur','TBMM’nin merkezi yapılmıştır']],
 [3,'a','Doğu sınırının kesinleşme sürecini yalnız Gümrü’yle tamamlanmış saymak neden eksiktir?','Moskova ve Kars gibi sonraki düzenlemeler ayrıca incelenmelidir','Sınır süreci çok aşamalıdır.',['Gümrü yalnız vergi kanunudur','Doğu cephesi hiç yoktur','Bütün sınırlar Uşi’de belirlenmiştir','Ankara yalnız bir muharebe adıdır']],
 [3,'c','1921 Ankara ile 1926 Ankara’yı ayırmak için en uygun ölçüt hangisidir?','Tarih, taraflar ve konu','Aynı şehir adı aynı belgeyi göstermez.',['Yalnız yazı tipi','Yalnız sayfa sayısı','Yalnız şehir adının aynılığı','Yalnız belge renginin benzerliği']],
 [3,'a','I. Gümrü 1920’dedir. II. Ankara-Fransa 1921’dedir. III. Hatay’ın Türkiye’ye katılması 1921’de tamamlanmıştır. Hangileri doğrudur?','I ve II','Hatay’ın katılışı 1939’dadır.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 ],trueFalse:[
 [1,'a','Gümrü, Millî Mücadele Doğu Cephesiyle ilişkilidir.','true','Ermenistan bağlamındadır.'],
 [2,'c','1921 ve 1926 Ankara antlaşmaları aynı konu ve taraflardan oluşur.','false','Şehir adı tek başına yeterli değildir.'],
 [3,'b','Bir şehrin sonraki unvanını savaşın ilk gününde verilmiş gibi kullanmak kronoloji hatası olabilir.','true','Kabul tarihleri ayrı kontrol edilir.'],
 ],fillBlank:[
 [1,'a','Gümrü Antlaşması ___ yılındadır.','1920','3 Aralık bağlamıdır.',['1918','1921','1923']],
 [2,'c','1921 Ankara anlaşması TBMM ile ___ arasındadır.','Fransa','1926 Musul sürecinden ayrılır.',['İngiltere','Irak','Yunanistan']],
 [3,'b','Güney şehirlerindeki mücadelede yerel ___ direnişi öne çıkar.','Kuvayı Milliye','Batı düzenli ordu süreci ayrı incelenir.',['Balkan Antantı','Boğazlar Komisyonu','Milletler Cemiyeti']],
 ],flashcard:[
 [1,'a','Kart: Doğu ve Gümrü','Kâzım Karabekir; Ermenistan; 1920.','Sonraki sınır düzenlemeleri ayrı.'],
 [2,'b','Kart: Güneyin örgütlenmesi','Yerel direniş öne çıkar; şehirlerin tarihleri ayrı okunur.','Unvan tarihleriyle karıştırılmaz.'],
 [3,'c','Kart: İki Ankara','1921 Fransa/Güney; 1926 Musul/Irak sınırı.','Taraf ve konu birlikte kontrol edilir.'],
 ],recall:[
 [1,'a','Gümrü için yıl ve karşı tarafı söyle.','1920, Ermenistan.','Doğu bağlamıdır.'],
 [2,'c','Sakarya ile 1921 Ankara’nın zaman ilişkisini açıkla.','Ankara anlaşması Sakarya sonrasındadır.','Askerî ve diplomatik aşama ayrılır.'],
 [3,'a','Gümrü’nün varlığı neden bütün Doğu sınırı sürecini bitmiş saydırmaz?','Sonraki Moskova ve Kars düzenlemeleri de vardır.','Aşamalı süreçtir.'],
 ],compass:[
 [1,'a','1920 Ermenistan anlaşmasını sınıflandıracaksın. Hangi belge uygundur?','Gümrü','Doğu cephesi bağlamıdır.',['Uşi','Ankara-Fransa','Montrö','Balkan Antantı']],
 [2,'c','Fransa 1921 dosyasına 1926 Musul hükümleri eklenmiş. Nasıl düzeltirsin?','Taraf, tarih ve konuya göre iki dosyayı ayırmak','Aynı şehir adı yeterli değildir.',['İkisini tek anlaşma saymak','Bütün tarihleri 1939 yapmak','İkisini deniz muharebesi saymak','Musul’u Gümrü’ye taşımak']],
 [3,'a','Doğu sınırında yalnız Gümrü okunmuş. Uygun sonraki kontrol nedir?','Moskova ve Kars’ın ilgili düzenlemelerini karşılaştırmak','Kapsamın eksik aşamaları araştırılır.',['Bütün hükümleri Londra’ya bağlamak','Sınırı yalnız şehir unvanıyla çizmek','Diplomasiyi savaş günüyle özdeşlemek','Kronolojiyi tamamen kaldırmak']],
 ]});

import {deepen,section} from './shared.ts';
const url='https://openstax.org/books/principles-economics-3e/pages/5-3-elasticity-and-pricing';
export const taxWelfareSpec=deepen('tax-welfare','Ekonomi','Birim vergi, yük paylaşımı ve refah hesabı','Esneklik ve vergi · özgün doğrusal model',url,{
 a:section('Vergi yükü ve esneklik · standart rekabet modeli','Hukuki ödeme ile ekonomik yükü ayırır.','Ekonomik vergi yükü alıcı/satıcının göreli esnekliğine bağlıdır; daha az esnek taraf daha çok yük taşır. Vergiyi idareye kimin ödediği tek başına nihai ekonomik yükü belirlemez. Modelde birim vergi alıcının ödediği fiyat ile satıcının net aldığı fiyat arasında fark oluşturur.',url),
 b:section('Özgün model: Qd=200−4Pb, Qs=2Ps−10, Pb−Ps=9','Vergili dengeyi ve yükü denklemden bulur.','Sayısal soruların tümü varsayımsal rekabetçi tek piyasa içindir; dışsallık/kaçakçılık/idari maliyet yok. Vergisiz ortak fiyat 35, miktar 60. Birim vergi9 sonrası satıcı fiyatı29, alıcı fiyatı38, miktar48. Alıcı birim yük3, satıcı6. Bunlar gerçekleşmiş ülke verisi değildir.',url),
 c:section('Özgün doğrusal refah hesabı · aynı model','Vergi hasılatı, rant ve kaybı ayırır.','Talebin fiyat ekseni kesişimi50, ters arzın kesişimi5. Vergi hasılatı9×48=432; dara kaybı(1/2)×9×(60−48)=54. Vergi sonrası tüketici rantı(1/2)×(50−38)×48=288, üretici rantı(1/2)×(29−5)×48=576. Hasılat varsayımsal sosyal toplamda transfer sayılır; bütün gerçek vergi sonuçlarına genellenmez.',url),
},{quiz:[
 [1,'a','Verginin ekonomik yükünü belirlemede öncelikle hangi ilişki incelenir?','Arz ve talebin göreli esnekliği','Hukuki ödeme merciinden farklıdır.',['Yalnız tahsil dairesinin adı','Yalnız satıcının ticaret unvanı','Yalnız faturanın biçimi','Yalnız ödeme takvimi']],
 [1,'a','Diğer koşullar aynı standart modelde arz talebe göre daha az esnekse yükün çoğu hangi tarafa düşer?','Satıcıya','Daha az esnek taraf daha çok taşır.',['Alıcıya','Her durumda bütünü devlete','Her durumda bütünü yabancıya','Her durumda hiç kimseye']],
 [1,'a','Birim vergi modelinde alıcı ve satıcı fiyatları arasındaki fark hangi büyüklüğe eşittir?','Birim vergiye','Pb−Ps=t.',['Toplam vergi hasılatına','Toplam üretim miktarına','Talebin fiyat kesişimine','Toplam sabit maliyete']],
 [2,'b','Qd=200−4P, Qs=2P−10 olan vergisiz piyasada denge fiyatı kaçtır?','35','210=6P.',['25','30','40','45']],
 [2,'b','Aynı vergisiz modelde P=35 ise denge miktarı kaçtır?','60','200−140=60.',['35','48','70','90']],
 [2,'b','Qd=200−4Pb, Qs=2Ps−10, Pb−Ps=9 modelinde alıcı fiyatı kaçtır?','38','Ps29, Pb38.',['29','35','44','48']],
 [2,'b','Aynı vergi9 modelinde satıcının net fiyatı kaçtır?','29','200−4(Ps+9)=2Ps−10.',['26','35','38','44']],
 [2,'b','Vergi9 modelinde Pb=38 ve Ps=29 ise miktar kaçtır?','48','200−4×38=48.',['29','38','60','76']],
 [2,'b','Vergisiz fiyat35, vergili alıcı fiyat38 ise alıcının birim yükü kaçtır?','3','38−35.',['6','9','29','38']],
 [2,'b','Vergisiz fiyat35, vergili satıcı fiyat29 ise satıcının birim yükü kaçtır?','6','35−29.',['3','9','29','35']],
 [2,'c','Birim vergi9 ve vergili miktar48 olan örnekte vergi hasılatı kaçtır?','432','9×48.',['54','288','576','540']],
 [2,'c','Doğrusal modelde vergi9 ve miktarın60’tan48’e düşmesi halinde dara kaybı kaçtır?','54','9×12/2.',['108','432','12','6']],
 [2,'c','Talep fiyat kesişimi50, alıcı fiyat38, miktar48 ise tüketici rantı kaçtır?','288','12×48/2.',['576','432','450','54']],
 [2,'c','Ters arz fiyat kesişimi5, satıcı fiyat29, miktar48 ise üretici rantı kaçtır?','576','24×48/2.',['288','432','900','54']],
 [2,'b','Aynı vergi9 modelinde toplam alıcı yükü için doğru çarpım hangisidir?','3×48=144','Birim yük×vergili miktar.',['6×48=288','9×48=432','3×60=180','9×60=540']],
 [2,'b','Aynı modelde toplam satıcı yükü kaçtır?','288','6×48.',['144','432','180','360']],
 [3,'c','Vergisiz P35/Q60, talep kesişimi50, arz kesişimi5 ise tüketici ve üretici rantı toplamı kaçtır?','1350','15×60/2 + 30×60/2.',['900','450','1296','54']],
 [3,'c','Vergili tüketici rantı288, üretici rantı576, hasılat432 ise transferi içeren toplam kaçtır?','1296','288+576+432.',['864','1350','432','54']],
 [3,'c','Vergisiz toplam1350, vergi sonrası transfer dahil toplam1296 ise etkinlik kaybı kaçtır?','54','1350−1296.',['432','864','288','1296']],
 [3,'a','Vergiyi satıcı tahsil edip idareye ödüyor. Buradan tek başına hangi sonuç çıkarılamaz?','Bütün ekonomik yükün satıcıda olduğu','Fiyat ayarlamasıyla yük paylaşılır.',['Hukuki ödeme yükümlüsü satıcıdır','Birim vergi bir fiyat farkı yaratabilir','Esnekliklerin incelenmesi gerekir','Alıcı fiyatı değişebilir']],
 [3,'a','Talep tam esnek, arz normal yukarı eğimli ve diğer varsayımlar geçerliyse vergi yükü için standart sonuç hangisidir?','Satıcı tarafında kalır','Alıcı fiyatı yatay talebin üzerinde kalamaz.',['Tamamı alıcıya geçer','Hiçbir fiyat farkı oluşmaz','Bütün miktarlar mutlaka değişmez','Vergi hasılatı mutlaka negatif olur']],
 [3,'a','Arz tam esnek, talep normal aşağı eğimli ve diğer varsayımlar geçerliyse yükün standart sonucu hangisidir?','Alıcı tarafında kalır','Satıcı net fiyatı yatay arzda değişmez.',['Tamamı satıcıya geçer','Vergi her durumda yok sayılır','Talep her durumda yukarı eğimli olur','Bütün hasılat sıfır olmak zorundadır']],
 [3,'a','I. Hukuki ödeme ile ekonomik yük farklıdır. II. Göreli esneklik önemlidir. III. Satıcı ödüyorsa alıcı hiçbir yük taşıyamaz. Hangileri doğrudur?','I ve II','Üçüncü önerme yanlıştır.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 [3,'c','Vergi hasılatını dara kaybıyla özdeşlemek neden hatalıdır?','Hasılat transfer, dara kaybı gerçekleşmeyen yararlı işlemlerin net kaybıdır','Verilen dışsallıksız model için ayrım.',['Hasılat her durumda negatiftir','Dara kaybı her durumda hasılatın tamamıdır','Miktar değişimi hiçbir şekilde önemli değildir','Her vergi bütün üretimi sıfırlar']],
 [3,'b','Vergi9 modelinde alıcı payı3/9, satıcı payı6/9’dur. Doğru yük oranı hangisidir?','Alıcı 1/3, satıcı 2/3','Paylar birim vergiden hesaplanır.',['Alıcı 2/3, satıcı 1/3','Alıcı 1/2, satıcı 1/2','Alıcı tamamı, satıcı sıfır','Alıcı sıfır, satıcı tamamı']],
 ],trueFalse:[
 [1,'a','Verginin yasal ödeme yükümlüsü ile nihai ekonomik yükü aynı kavram değildir.','true','Göreli esneklik incelenir.'],
 [2,'b','Bu özgün vergi9 modelinde alıcı fiyat38, satıcı fiyat29’dur.','true','Fark9.'],
 [3,'c','Bu dışsallıksız modelde vergi hasılatının tamamı dara kaybıdır.','false','Transfer ile kayıp ayrıdır.'],
 ],fillBlank:[
 [1,'a','Standart modelde daha az ___ taraf daha fazla vergi yükü taşır.','esnek','Arz-talep göreli karşılaştırması.',['kayıtlı','yaşlı','kalabalık']],
 [2,'b','Özgün modelde vergi9 sonrası alıcı fiyatı38 ve satıcı fiyatı ___dır.','29','Fark9.',['35','38','47']],
 [3,'c','Doğrusal modelde9 vergi ve12 miktar kaybı dara kaybını ___ yapar.','54','9×12/2.',['108','432','12']],
 ],flashcard:[
 [1,'a','Kart: Vergi fiyat farkı','Alıcı fiyatı − satıcının net fiyatı = birim vergi.','Toplam hasılat farklı.'],
 [2,'b','Kart: Yük paylaşımı hesabı','Alıcı: yeni alıcı fiyatı−eski fiyat. Satıcı: eski fiyat−yeni net fiyat.','Birim yükler toplanınca vergi.'],
 [3,'c','Kart: Doğrusal dara kaybı','Dışsallıksız modelde 1/2 × birim vergi × miktar düşüşü.','Her gerçek piyasanın tüm sonucu değildir.'],
 ],recall:[
 [1,'a','Yük paylaşımında kimin ödediği neden yeterli değildir?','Fiyatlar ayarlanır; göreli esneklikler yükün dağılımını etkiler.','Hukuki ve ekonomik ayrım.'],
 [2,'c','Özgün modelin9 vergi/48 miktar hasılatını hatırla.','432.','9×48.'],
 [3,'c','Özgün modelde toplam rant kaybı ile net dara kaybı neden farklıdır?','Rant kaybının432’si vergi transferi,54’ü net etkinlik kaybıdır.','Model varsayımları korunur.'],
 ],compass:[
 [1,'a','Satıcının yasal ödeme yükümlüsünü gördün. Nihai yük için neyi ayrıca incelersin?','Arz/talebin göreli esnekliğini','Yalnız kanuni ödeme yeterli değil.',['Yalnız tahsil dairesi adını','Yalnız satıcı unvanını','Yalnız faturanın biçimini','Yalnız ödeme takvimini']],
 [2,'b','Qd/Qs fiyatlarını vergili dengede çözeceksin. Hangi koşulu eklersin?','Pb−Ps=birim vergi','İki farklı fiyatı bağlar.',['Pb=Ps her durumda','Pb+Ps=toplam nüfus','Qd+Qs=birim vergi','Ps=vergi hasılatı']],
 [3,'c','Refah tablosunda432 hasılat ve54 dara kaybı var. Hangi yorumu seçersin?','Transferi net etkinlik kaybından ayırmak','Bu modelde farklı bileşenler.',['432’nin tamamını net kayıp saymak','54’ü tüketici fiyatı saymak','Hasılatı her durumda negatif saymak','Vergiyi miktardan bağımsız varsaymak']],
 ]});

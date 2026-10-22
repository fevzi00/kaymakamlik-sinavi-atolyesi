import {finalPack,section} from './shared.ts';
const url='https://openstax.org/books/principles-macroeconomics-3e/pages/b-the-expenditure-output-model';
export const macroModelSpec=finalPack('macro-model','Ekonomi','Vergi ve ithalatlı modelde gelir dengesi ve çarpan','Harcama-gelir modeli · özgün açık ekonomi denklemleri',url,{
 a:section('Model çerçevesi · fiyat sabit, kapasite yeterli','Basitleştirilmiş talep modelini gerçek ekonomi tahmininden ayırır.','Fiyatların ve faiz etkilerinin sabit tutulduğu, üretimin talebe uyabildiği doğrusal modelde Y=C+I+G+X−M. C kullanılabilir gelire bağlıdır. Vergi ve ithalat gelirden sızıntı oluşturabilir; sabit diğer katsayılarla daha yüksek marjinal ithalat eğilimi çarpanı küçültür. Sonuçlar model koşulları dışına otomatik taşınmaz.',url),
 b:section('Özgün denklemler · C=40+0,75(Y−T), T=0,2Y','Denge ve çarpanı cebirle hesaplar.','I=70,G=90,X=80,M=0,1Y. Bütün sayılar varsayımsal aynı birimdir. C=40+0,6Y; AE=280+0,5Y; Y=560, harcama çarpanı 2. Ek götürü vergi T0 getirilirse AE sabit terimi −0,75T0 değişir; götürü vergi çarpanı −1,5. G+20 → Y+40; T0+20 → Y−30; birlikte G+20/T0+20 → Y+10. Yıl veya ülkeye ait ölçüm değildir.',url),
},{quiz:[
 [1,'a','Harcama-gelir modelinde C=c(Y−T)+C0 tüketimi doğrudan hangi gelire bağlar?','Kullanılabilir gelire','Vergi sonrası gelir Y−T’dir.',['Yalnız ihracat gelirine','Yalnız kamu borç stokuna','Yalnız nominal faiz oranına','Yalnız nüfus artışına']],
 [1,'b','T=0,2Y varsayımında oransal vergi katsayısı hangisidir?','0,2','Gelirin beşte biri vergi olarak modellenmiştir.',['0,1','0,5','0,6','0,75']],
 [1,'b','M=0,1Y denkleminde marjinal ithalat eğilimi hangisidir?','0,1','Gelirdeki bir birim artış ithalatı 0,1 artırır.',['0,2','0,5','0,75','1']],
 [2,'b','C=40+0,75(Y−0,2Y), I=70, G=90, X=80 ve M=0,1Y ise toplam harcama denklemi hangisidir?','AE=280+0,5Y','C=40+0,6Y; net ihracat 80−0,1Y.',['AE=280+0,7Y','AE=200+0,5Y','AE=280+0,6Y','AE=240+0,75Y']],
 [2,'b','Varsayımsal AE=280+0,5Y modelinde gelir dengesi kaçtır?','560','Y=AE → 0,5Y=280.',['140','280','420','1120']],
 [2,'b','AE=280+0,5Y modelinde otonom harcama çarpanı kaçtır?','2','1/(1−0,5).',['0,5','1','1,5','4']],
 [3,'b','C=40+0,75(Y−T), T=0,2Y+T0 ve M=0,1Y modelinde T0 20 artarsa diğerleri sabitken denge gelirindeki değişim kaçtır?','−30','Götürü vergi çarpanı −0,75/(1−0,5)=−1,5; −1,5×20.',['−40','−20','20','40']],
 [3,'b','Aynı vergi-ithalat modelinde G ve ek götürü vergi T0 birlikte 20 artırılırsa denge gelir değişimi kaçtır?','10','2×20−1,5×20=10; basit kapalı ekonomi birim çarpanı burada varsayılmaz.',['0','20','30','40']],
 [3,'a','Diğer katsayılar değişmeden marjinal ithalat eğilimi yükselirse bu doğrusal modelde harcama çarpanı nasıl etkilenir?','Küçülür','Yurtiçi harcamaya dönen gelir payı azalır; modelin istikrarlı bölgesi esas alınır.',['Her durumda büyür','Mutlaka sıfır olur','Her durumda değişmez','Vergi katsayısıyla ilgisiz olarak sonsuz olur']],
 ],trueFalse:[
 [1,'a','Bu modelde net ihracat X−M şeklinde toplam harcamaya girer.','true','İthalat yurtiçi üretim harcamasından çıkarılır.'],
 [2,'b','AE=280+0,5Y modelinde gelir dengesi 280’dir.','false','Denge 560; 280 yalnız otonom harcamadır.'],
 [3,'b','Vergi-ithalat modelindeki eşit G ve T0 artışında çarpanın her durumda bir olduğu varsayılamaz.','true','Belirtilen modelde eşit 20 artışı Y’yi 10 artırır.'],
 ],fillBlank:[
 [1,'a','Vergi sonrası tüketim denklemindeki Y−T, ___ gelirdir.','kullanılabilir','Brüt gelirden vergiyi çıkar.',['yalnız ihracattan oluşan','yalnız faizden oluşan','tamamen ithal']],
 [2,'b','AE=280+0,5Y modelindeki denge gelir ___.','560','Y=AE koşulu.',['140','280','420']],
 [3,'b','Bu modelde G 20 artıp T0 değişmezse denge gelir ___ artar.','40','Harcama çarpanı 2’dir.',['10','20','30']],
 ],flashcard:[
 [1,'a','Model kartı: toplam harcama kimliği','C+I+G+X−M','Modelde ithalat yurtiçi üretime yönelmiş harcamadan çıkarılır.'],
 [2,'b','Denge kartı: AE=280+0,5Y','Denge gelir 560; harcama çarpanı 2','Otonom harcama ile denge geliri farklı büyüklüktür.'],
 [3,'b','Politika kartı: eşit harcama ve götürü vergi artışı','Verilen modelde +20 G ve +20 T0 → +10 Y','Oransal vergi/ithalat varken basit kapalı model sonucunu körlemesine kullanma.'],
 ],recall:[
 [1,'a','Yurtiçi üretim harcamasını hesaplamak için ihracat ve ithalatın işaretlerini hatırla.','İhracat eklenir, ithalat çıkarılır.','Y=C+I+G+X−M.'],
 [2,'b','Denge hesabında Y=280+0,5Y denklemini çöz.','Y=560','0,5Y=280.'],
 [3,'b','G artışı ile götürü vergi artışı aynı miktardayken neden bu modelde Y değişimi sıfır değildir?','Harcama çarpanı 2, götürü vergi çarpanı −1,5’tir; net etki pozitiftir.','+20 için net +10.'],
 ],compass:[
 [1,'b','Tüketim denkleminde oransal vergi unutulmuş. İlk neyi düzeltirsin?','Y−T yerine 0,8Y kullanılacağını belirlerim','T=0,2Y; vergi sonrası tüketim katsayısı 0,6 olur.',['İthalatı her durumda sıfırlarım','İhracatı kamu harcamasıyla özdeşleştiririm','Vergiyi gelirden çıkarmak yerine iki kez eklerim','Denge koşulunu kaldırırım']],
 [2,'b','AE sabit terimi 280 diye gelir dengesi 280 seçilmiş. Doğru kontrol hangisidir?','Y=AE eşitliğini çözerek 560 sonucunu bulmak','Otonom harcama çarpan etkisinden önceki terimdir.',['Y’yi nüfusa eşitlemek','Bütün vergileri ithalat saymak','AE eğimini gelire eklememek','Sabit terimi faiz oranı kabul etmek']],
 [3,'a','Bu modelin sonucundan Türkiye’de her kamu harcaması artışı kesin iki kat üretim sağlar deniliyor. Nasıl düzeltirsin?','Sonucu fiyat/kapasite ve sabit katsayı varsayımlarıyla sınırlarım','Varsayımsal model gerçek ekonominin koşulsuz tahmini değildir.',['Çarpanı bütün ülkelerde kanuni sınır sayarım','Gerçek verilerde bütün faizleri sıfır kabul ederim','Modeli gelecekteki sınav sonucu garantisi yaparım','Harcama kimliğini belediye borç limiti sayarım']],
 ]});

import {deepen,section} from './shared.ts';
const url='https://openstax.org/books/principles-economics-3e/pages/b-indifference-curves';
export const preferencesSpec=deepen('preferences','Ekonomi','Kayıtsızlık, gelir-ikame etkileri ve köşe çözümü','Tüketici teorisi · özgün sepet modelleri',url,{
 a:section('Kayıtsızlık ve bütçe · standart tercihler','Aynı fayda ile bütçeye erişimi ayırır.','Kayıtsızlık eğrisi aynı faydayı veren sepetlerdir. Standart monoton/dışbükey tercihlerde eğriler kesişmez; daha yüksek fayda daha iyi tercihi temsil eder. İç teğet optimum koşulu MRS=Px/Py’dir; köşe çözümlerinde teğetlik zorunlu değildir. Modelde iki pozitif fiyatlı bölünebilir mal ve gelir bütçesi vardır.',url),
 b:section('Özgün U=XY; M=360, Px=12, Py=24','Denklemle iç optimumu ve erişilebilirliği bulur.','U=XY için MUx=Y, MUy=X, MRS=Y/X. Bütçe12X+24Y=360; optimumX15,Y7,5, fayda112,5. X30/Y0 ve X0/Y15 bütçe uçlarıdır. Aynı faydadaki bir sepet her zaman aynı bütçede erişilebilir değildir. Bu hesaplar kaynaktaki örneklerden uyarlanmış değil özgün modellerdir.',url),
 c:section('Gelir/ikame ve özgün köşe/tamamlayıcı modeller','Fiyat etkisini ve optimum türlerini ayırır.','Hicks ikame etkisi yeni göreli fiyatlarda eski faydayı koruyan karşılaştırmadır; gelir etkisi satın alma gücü değişimidir, nominal gelir değişmek zorunda değildir. U=2X+Y, aynı bütçede X birim harcama başına daha çok fayda sağlar: köşeX30/Y0. U=min(2X,Y) aynı bütçede tamamlayıcı dengeY=2X: X6/Y12.',url),
},{quiz:[
 [1,'a','Bir kayıtsızlık eğrisinin bütün noktaları hangi özelliği taşır?','Aynı fayda düzeyi','Aynı harcama zorunlu değildir.',['Aynı fiyat zorunluluğu','Aynı gelir zorunluluğu','Aynı toplam miktar zorunluluğu','Aynı üretim maliyeti']],
 [1,'a','İki malın fiyatları ve nominal gelir sabitken bütçe doğrusunun eğimini hangi oran belirler?','−Px/Py','X yatay, Y dikey eksendedir.',['−M/Px','−M/Py','Px+Py','M×Px']],
 [1,'c','Fiyat değişimindeki gelir etkisi neyi ifade eder?','Satın alma gücündeki değişimi','Nominal gelirin mutlaka değişmesi gerekmez.',['Yalnız işveren maaş artışını','Yalnız toplam üretim maliyetini','Yalnız devlet vergi hasılatını','Yalnız nüfus değişimini']],
 [2,'b','Gelir360, X fiyat12 ise yalnız X alınabilen bütçe ucu kaçtır?','30','360/12.',['12','15','24','36']],
 [2,'b','Gelir360, Y fiyat24 ise yalnız Y alınabilen bütçe ucu kaçtır?','15','360/24.',['7,5','12','24','30']],
 [2,'b','U=XY, M360, Px12, Py24 ve iç optimumda X kaçtır?','15','Y/X=1/2;12X+24(X/2)=360.',['6','7,5','12','30']],
 [2,'b','Aynı U=XY modelinde optimum Y kaçtır?','7,5','Y=X/2.',['6','12','15','30']],
 [2,'b','U=XY için X15/Y7,5 sepetindeki fayda kaçtır?','112,5','15×7,5.',['22,5','45','90','225']],
 [2,'b','U=XY için X15/Y7,5’te MRS=Y/X kaçtır?','0,5','7,5/15.',['2','7,5','15','22,5']],
 [2,'b','Px12/Py24 bütçesinde X10/Y10 sepetinin harcaması ve erişimi hangisidir?','360; bütçe üzerindedir','120+240=360.',['240; bütçe dışında','480; bütçe içinde','360; bütçe dışında','120; bütçe üzerinde']],
 [2,'b','Aynı bütçede X20/Y10 sepeti için hangisi doğrudur?','480; bütçe dışındadır','240+240=480>360.',['360; bütçe üzerindedir','240; bütçe içindedir','480; bütçe içindedir','120; bütçe dışındadır']],
 [2,'b','U=XY’de X10/Y10 ile X20/Y5 sepetlerinin faydası nasıl karşılaştırılır?','İkisi de100’dür','Fayda eşitliği harcama eşitliği değildir.',['İlki100, ikincisi200','İlki20, ikincisi25','İlki200, ikincisi100','İlki10, ikincisi20']],
 [2,'c','U=2X+Y, Px12/Py24 modelinde X’in birim harcama başına faydası kaçtır?','1/6','2/12.',['1/24','1/12','2','12']],
 [2,'c','U=2X+Y, M360, Px12/Py24 modelinde optimum sepet hangisidir?','X30/Y0','X harcama başına daha üstün; köşe.',['X0/Y15','X15/Y7,5','X6/Y12','X10/Y10']],
 [2,'c','U=min(2X,Y) modelinde iki malın dengeli kullanım oranı hangisidir?','Y=2X','Faydayı iki bileşenin küçüğü belirler.',['X=2Y','Y=X/2','Y=3X','Y=0']],
 [2,'c','U=min(2X,Y), M360, Px12/Py24 modelinde optimum sepet hangisidir?','X6/Y12','12X+24(2X)=360.',['X12/Y6','X15/Y7,5','X30/Y0','X0/Y15']],
 [3,'a','Teğet optimum koşulunu bütün tercih modellerine zorunlu saymak neden hatalıdır?','Köşe ve dirsek optimumları teğet çözüm olmayabilir','İç optimum ile tüm optimumları ayır.',['Bütçe hiçbir modelde önemli değildir','Pozitif fiyat bütün tercihleri sıfırlar','Fayda bütün mallarda sabit olmak zorundadır','Her tercih doğrusal olmak zorundadır']],
 [3,'b','U=XY, fiyatlar12 ve24 sabit, gelir540 olursa optimum X/Y hangisidir?','22,5 / 11,25','Gelir yarı yarıya iki mala; X540/24,Y540/48.',['15 / 7,5','30 / 15','45 / 22,5','11,25 / 22,5']],
 [3,'b','U=XY’de fiyatlar12/24’ten24/48’e çıkıp gelir360 kalırsa optimum sepet hangisidir?','X7,5/Y3,75','Göreli fiyat aynı, satın alma gücü yarı.',['X15/Y7,5','X30/Y15','X3,75/Y7,5','X15/Y0']],
 [3,'c','Hicks ikame etkisi karşılaştırmasında hangi unsur sabit tutulur?','Başlangıç fayda düzeyi','Yeni göreli fiyatlarla telafi edilmiş bütçe.',['Her iki malın fiyatı','Her durumda nominal gelir','Her durumda toplam mal miktarı','Her durumda satıcının hasılatı']],
 [3,'c','Standart tercihlerde X göreli olarak pahalanırsa telafi edilmiş ikame etkisinin X yönü hangisidir?','X’ten uzaklaşma yönünde','Toplam etki gelir etkisiyle ayrıca.',['Her durumda X’e doğru','Her durumda tüm malların yok olması','Yalnız nominal maaş artışı','Her durumda X fiyatının sıfırlanması']],
 [3,'b','X10/Y10 ve X20/Y5 aynı fayda100 verir. Px12/Py24 iken harcamaları nasıl karşılaştırılır?','İkisi de360’dır; bu özel örnekte harcamaları da eşittir','120+240 ve240+120. Genel aynı fayda eşit harcama demek değildir.',['İlki240, ikincisi480','İlki480, ikincisi240','İlki100, ikincisi100','İlki360, ikincisi540']],
 [3,'b','U=XY’de X5/Y20 fayda100 verir; Px12/Py24 bütçesi360 ise hangisi doğrudur?','Aynı fayda100 olmasına rağmen540 harcama ile erişilemez','60+480=540.',['Aynı fayda her durumda erişimi garanti eder','Harcama100 olduğundan bütçededir','Harcama360 olduğundan bütçe üzerindedir','Fayda20 olduğundan bütün sepetlerle aynıdır']],
 [3,'c','U=2X+Y modelindeki köşe optimumundan hangi sonuç çıkarılamaz?','Bütün tüketici tercihleri her durumda aynı köşeyi seçer','Tercih fonksiyonu ve fiyat oranı özel.',['X’in fayda/fiyat oranı daha yüksektir','Verilen modelde X30/Y0 seçilir','İç teğet optimum yoktur','Fiyat oranı kararı etkiler']],
 [3,'a','I. Aynı fayda sepetleri aynı eğride olabilir. II. Erişim için bütçe ayrıca incelenir. III. Aynı fayda her durumda aynı harcamadır. Hangileri doğrudur?','I ve II','Fayda ile bütçe farklı.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 ],trueFalse:[
 [1,'a','Kayıtsızlık eğrisi aynı faydayı temsil eder; bütçe ayrıca incelenir.','true','Tercih ve erişim farklı.'],
 [2,'c','Fiyat değişiminde gelir etkisi için nominal maaşın mutlaka değişmesi gerekir.','false','Satın alma gücü etkisidir.'],
 [3,'c','Tam ikame modelinde köşe optimumu iç teğetlik olmadan mümkün olabilir.','true','Model varsayımları önemlidir.'],
 ],fillBlank:[
 [1,'b','360 gelir ve12 X fiyatında yalnız X bütçe ucu ___ olur.','30','360/12.',['15','24','36']],
 [2,'c','U=min(2X,Y) tamamlayıcılıkta dengeli kullanım Y=___X’tir.','2','İki fayda bileşeni eşit.',['0,5','1','3']],
 [3,'b','U=XY’de fiyat12/24, gelir360 iç optimumunda Y/X=___ olur.','0,5','Fiyat oranı12/24.',['2','12','24']],
 ],flashcard:[
 [1,'a','Kart: Tercih ve erişim','Kayıtsızlık: aynı fayda. Bütçe: alınabilir sepetler.','İki farklı test.'],
 [2,'c','Kart: Hicks karşılaştırması','Yeni göreli fiyatlarda başlangıç faydasını koruyan telafi.','Nominal gelir zorunlu sabit değil.'],
 [3,'c','Kart: Teğet, köşe, dirsek','İç düzgün optimum, tam ikame köşesi ve tamamlayıcı dirseği farklı çözümler olabilir.','Tek koşulu tüm modellere yayma.'],
 ],recall:[
 [1,'c','Gelir etkisindeki gelir neyi anlatır?','Fiyat değişiminin satın alma gücüne etkisini.','Nominal maaş değişimi şart değil.'],
 [2,'b','U=XY bütçesi360/12/24’ün iç optimumunu hatırla.','X15,Y7,5.','Fayda112,5.'],
 [3,'c','U=min(2X,Y) bütçesi360/12/24’te optimumu çöz.','Y=2X;60X=360;X6,Y12.','Dirsek ve bütçe birlikte.'],
 ],compass:[
 [1,'a','Aynı fayda veren iki sepet gördün. Satın alınabilirlik için neyi ayrıca kontrol edersin?','Bütçe harcamasını','Tercih bilgisi yetmez.',['Yalnız faydanın adını','Yalnız satıcı unvanını','Yalnız ürünlerin etiket rengini','Yalnız tüketicinin yaşını']],
 [2,'c','Tercih U=2X+Y doğrusal; fayda/fiyatlar farklı. Nasıl çözersin?','Daha yüksek fayda/fiyat veren köşeyi incelemek','İç teğetliği zorlamazsın.',['Her durumda yarı yarıya almak','Her durumda her iki fiyatı yok saymak','Her durumda toplam faydayı sıfırlamak','Her durumda tamamlayıcı dirseği aramak']],
 [3,'c','İkame etkisini Hicks biçiminde ayıracaksın. Hangi karşılaştırmayı kurarsın?','Yeni fiyat oranında eski fayda korunacak telafiyi','Toplam değişimin iki bileşeni ayrılır.',['Her iki fiyatı ve her sepeti sabit tutmayı','Nominal maaş artışını tek ölçüt saymayı','Yalnız toplam satış hasılatını hesaplamayı','Bütçeyi bütün karşılaştırmadan çıkarmayı']],
 ]});

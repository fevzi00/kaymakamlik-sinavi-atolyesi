import {pack,section} from './shared.ts';
const fiscal='https://openstax.org/books/principles-economics-3e/pages/30-4-using-fiscal-policy-to-fight-recession-unemployment-and-inflation';
const aggregate='https://openstax.org/books/principles-economics-3e/pages/24-2-building-a-model-of-aggregate-demand-and-aggregate-supply';
export const macroSpec=pack('macro','Ekonomi','Maliye politikası, makro denge ve çarpan','Makroekonomi · açık varsayımlı özgün modeller',fiscal,{
 a:section('Maliye politikası · talep yönetimi','Harcama/vergi araçlarını para politikasından ayırır.','Genişletici maliye politikası harcama artışı veya vergi azaltımıyla talebi destekleyebilir; daraltıcı politika tersi yöndedir. Otomatik dengeleyici yeni karar gerektirmeden çalışır; kamu harcamasıyla bankanın fonlama işlemi farklı araçlardır.',fiscal),
 b:section('Toplam talep/arz · kapasite koşulları','Politika etkisini kapasite ve eğri varsayımlarıyla yorumlar.','Standart AD-AS modelinde talep artışı kapasite durumuna göre üretim ve fiyatı farklı etkiler. Negatif kısa dönem arz şokunda üretim düşerken fiyat artabilir. Model koşulu belirtilmeden her politika için kesin ve aynı büyüklükte sonuç ileri sürülmez.',aggregate),
 c:section('Özgün kapalı ekonomi modeli · Y=C+I+G; C=a+cY','Verilen denklemden denge ve harcama değişimini çözer.','Bu paketin sayısal modeli vergisiz, dış ticaretsiz, sabit fiyatlı ve kullanılmayan kapasiteli varsayımsal ekonomidir. I ve G otonomdur, 0<c<1. Denklem çözümünde Y=(a+I+G)/(1−c), harcama çarpanı 1/(1−c) bulunur; gerçek ekonomi için koşulsuz tahmin değildir.',fiscal),
}, {
 quiz:[
 [1,'a','Aşağıdakilerden hangisi genişletici maliye politikası aracı olabilir?','Kamu harcamasını artırmak','Talep destekleme yönündedir.',['Kamu harcamasını azaltmak','Vergi yükünü artırmak','Merkez bankasının ters reposu','Merkez bankasının banknot tasarımı']],
 [1,'a','Vergi ve kamu harcaması değişiklikleri öncelikle hangi politika alanıdır?','Maliye politikası','Para politikası araçlarından ayrılır.',['Kur politikası','Emisyon işlemi','Açık piyasa işlemi','Rezerv yönetimi']],
 [1,'c','Verilen tüketim fonksiyonunda gelirdeki ek birimin tüketime giden payı hangi kavramdır?','Marjinal tüketim eğilimi','c katsayısı ek gelir tepkisidir.',['Toplam tasarruf','Ortalama maliyet','İhracat fiyatı','Toplam vergi']],
 [2,'c','Vergisiz/dış ticaretsiz sabit fiyatlı modelde C=20+0,8Y, I=10, G=10 ve Y=C+I+G’dir. Denge gelir kaçtır?','200','0,2Y=40 → Y=200.',['40','80','160','240']],
 [2,'c','Aynı açık model varsayımlarında c=0,75 için harcama çarpanı kaçtır?','4','1/(1−0,75)=4.',['0,25','0,75','3','5']],
 [2,'c','Çarpanı 4 olan verilmiş modelde otonom harcama 15 artarsa denge gelir artışı kaçtır?','60','4×15=60.',['15','30','45','75']],
 [2,'a','Ekonomik daralmada mevcut işsizlik ödeneğinin hak sahiplerine yeni politika kararı olmadan artması hangi işleve örnektir?','Otomatik dengeleyici','Mevcut kurala bağlı tepki ile yeni takdirî karar ayrılır.',['Yeni anayasa değişikliği','Tek seferlik faiz kararı','İhale ön yeterliği','Döviz kuru sabitlemesi']],
 [3,'b','Standart modelde üretim potansiyelin altındadır. Talep destekleyen maliye politikası için en uygun ifade hangisidir?','Üretimi destekleyebilir; fiyat etkisi de kapasiteye bağlı incelenir','Koşulsuz fiyat ve üretim garantisi verilmez.',['Her durumda yalnız fiyat düşer','Her durumda üretim kesin aynı kalır','Kapasite hiçbir sonucu etkilemez','Talep artışı bütün maliyetleri yok eder']],
 [3,'b','Diğer koşullar sabitken kısa dönem toplam arz sola kayıyor. Standart AD-AS sonucu hangi yöndedir?','Üretim azalması ve fiyat düzeyi artışı','Negatif arz şoku iki sorunu birlikte doğurabilir.',['Üretim artışı ve fiyat düşüşü','Üretim ve fiyatın zorunlu sabitliği','Yalnız toplam verginin sıfırlanması','Yalnız nüfusun artışı']],
 [3,'c','I. Verilen modelde c arttıkça çarpan artar. II. Sonuç dış ticaret ve vergi yok varsayımına bağlıdır. III. Çarpan her gerçek ekonomide aynı kesin sonucu verir. Hangileri doğrudur?','I ve II','Basit model koşulsuz gerçek tahmin değildir.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 ],trueFalse:[
 [1,'a','Kamu harcaması ile merkez bankası fonlaması aynı politika aracı değildir.','true','Maliye ve para politikası ayrılır.'],
 [2,'c','Verilen basit modelde c=0,6 ise harcama çarpanı 2,5’tir.','true','1/0,4=2,5.'],
 [3,'b','Talep artışı üretim kapasitesi ne olursa olsun aynı kesin reel sonucu verir.','false','Kapasite ve arz koşulu önemlidir.'],
 ],fillBlank:[
 [1,'a','Harcama azaltımı ve vergi artışı talebi sınırlamak için ___ maliye politikasında kullanılabilir.','daraltıcı','Araç yönü belirtilmiştir.',['genişletici','yalnız para','yalnız kur']],
 [2,'c','Basit modelde c=0,5 ise harcama çarpanı ___ olur.','2','1/(1−0,5)=2.',['0,5','1','5']],
 [3,'c','Çarpan 5 ve otonom harcama artışı 8 ise aynı modelde gelir artışı ___ olur.','40','5×8=40.',['8','13','25']],
 ],flashcard:[
 [1,'a','Kart: Maliye araçları','Kamu harcaması ve vergiler.','Merkez bankası fonlamasından ayrılır.'],
 [2,'c','Kart: Basit model çarpanı','Vergisiz/dış ticaretsiz modelde 1/(1−c).','Varsayımlar açık tutulur.'],
 [3,'b','Kart: Kapasite farkı','Aynı talep desteği farklı arz koşullarında farklı üretim/fiyat etkisi yaratabilir.','Kesin sonuç genellemesi yapılmaz.'],
 ],recall:[
 [1,'a','Otomatik dengeleyici ile yeni harcama kararını ayır.','İlki mevcut kurala bağlı tepki, ikincisi yeni takdirî politika kararıdır.','Karar ihtiyacı farklıdır.'],
 [2,'c','c=0,8 modelinde otonom harcama 6 artarsa gelir değişimini bul.','Çarpan 5; gelir artışı 30.','Basit model varsayımları geçerlidir.'],
 [3,'b','Negatif arz şoku neden talep eksikliğiyle aynı sonuç değildir?','Üretim düşerken fiyat artabilir; talep kaymasından farklı mekanizmadır.','Eğrinin kayma yönü ayrılır.'],
 ],compass:[
 [1,'a','Vergi azaltımıyla talep desteği öneriliyor. Hangi politika başlığı uygundur?','Genişletici maliye politikası','Araç ve amaç uyumludur.',['Daraltıcı maliye politikası','Ters repo','Döviz rezerv satışı','Zorunlu karşılık tesisi']],
 [2,'c','Çarpan sorusunda vergi/dış ticaret ve fiyat varsayımları yazılmış. Çözümde ne yaparsın?','Verilen modeli bu varsayımlarla çözerim','Gerçek ekonomiye koşulsuz taşımam.',['Varsayımları tamamen yok sayarım','Her sonucu ülkenin gerçekleşmiş verisi sayarım','Faizi otomatik sıfır kabul ederim','Geliri fiyatın kendisi sayarım']],
 [3,'b','Politika notu kapasiteyi incelemeden kesin reel artış vaat ediyor. Hangi eksikliği işaretlersin?','Arz ve kapasite koşullarının incelenmemesi','Sonuç model koşullarına bağlıdır.',['Yalnız vergi adının yazılması','Yalnız harcama biriminin belirtilmesi','Yalnız denklemde değişken bulunması','Yalnız talep kavramının kullanılması']],
 ]});

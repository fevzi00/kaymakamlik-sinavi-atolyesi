import {finalPack,section} from './shared.ts';
const url='C:/Users/pc/Desktop/KAYMAKAMLIK/1062935086-I-dare-Hukuku-2026.pdf';
export const councilSpec=finalPack('council','Türkiye’de Mahalli İdareler','Belediye meclisinde yeter sayıları ve encümen karşılaştırması','2026 İdare Hukuku notları · fiziksel s.126–129 / 5393 m.20,22,33',url,{
 a:section('5393 m.22 · PDF fiziksel s.126–127','Toplantı çoğunluğu, katılan çoğunluğu ve alt sınırı birlikte uygular.','Olağan ilk toplantı üye tam sayısının salt çoğunluğuyla yapılır. Karar katılanların salt çoğunluğuyladır; üye tam sayısının dörtte birinden az olamaz. İlk toplantıda yeter sayı yoksa en geç üç günde sonraki toplantı yapılır; burada en az dörtte bir üye gerekir. Kesirli asgari sayılar yukarı yuvarlanır. Özel karar çoğunluğu gerektiren işlemler örneklere dahil değildir.',url),
 b:section('5393 m.20,33 · PDF fiziksel s.126,129','Meclis ile 5393 encümeninin süre ve bileşimini ayırır.','Meclis her ayın ilk haftası önceden belirlenen günde toplanır; bütçe görüşmesine rastlayan toplantı en çok 20, diğerleri en çok 5 gündür. 5393 encümeni il belediyeleri ve nüfusu 100.000’in üzerindeki belediyelerde 7, diğerlerinde 5 kişidir. İl belediyesi olma şartı nüfustan bağımsızdır. Büyükşehir encümeninin özel rejimi bu örneklerin dışındadır.',url),
 c:section('Özgün yeter sayı örnekleri','İki alt sınırın büyüğünü hesaplar.','Tam sayı 21’de ilk toplantı için 11, dörtte bir alt sınır için 6 gerekir. Katılan 13 ise karar 7; yeter sayısız ilk toplantı sonrasında usulünce yapılan ikinci toplantıya 7 katılmışsa karar en az 6’dır: katılan çoğunluğu 4 olsa da tam sayının dörtte biri 6 şartı korunur. Tam sayı 20, katılan 12 için karar 7’dir.',url),
},{quiz:[
 [1,'a','Olağan ilk belediye meclisi toplantısında genel toplantı yeter sayısı hangisidir?','Üye tam sayısının salt çoğunluğu','Özel ikinci toplantı rejimiyle karıştırma.',['Katılanların dörtte biri','Her durumda yalnız başkan','Üye tam sayısının onda biri','Bütün üye muhtarların oybirliği']],
 [1,'b','5393 encümeninin il belediyelerindeki toplam üye sayısı kaçtır?','7','İl belediyesi olması bağımsız koşuldur.',['3','4','5','9']],
 [1,'b','Belediye meclisinin bütçe görüşmesine rastlayan toplantısının genel azami süresi kaç gündür?','20','Diğer toplantılar için genel süre 5 gündür.',['3','5','10','30']],
 [2,'c','Üye tam sayısı 21 olan mecliste olağan ilk toplantı için en az kaç üye bulunmalıdır?','11','21’in yarısından fazlası 11’dir.',['5','6','10','13']],
 [2,'c','Tam sayısı 21 olan meclisin geçerli toplantısına 13 üye katılmıştır. Özel çoğunluk gerekmeyen karar için en az kaç kabul oyu gerekir?','7','Katılan çoğunluğu 7, dörtte bir alt sınır 6; büyük olan 7’dir.',['4','5','6','11']],
 [2,'b','İl belediyesi olmayan, nüfusu tam 100.000 olan belediyenin 5393 encümeni kaç kişidir?','5','100.000’in üzeri şartı tam 100.000’de sağlanmaz; il belediyesi de değildir.',['3','4','7','9']],
 [3,'c','Tam sayısı 21 olan meclisin ilk toplantısı yeter sayısız kalmış; usulünce ikinci toplantıya 7 üye katılmıştır. Genel karar için en az kaç kabul oyu gerekir?','6','Katılan salt çoğunluğu 4 olsa da tam sayının dörtte birinden az karar olmaz.',['3','4','5','7']],
 [3,'c','Tam sayısı 20 olan meclisin geçerli toplantısına 12 üye katılmıştır. Genel karar yeter sayısı kaçtır?','7','Katılan çoğunluğu 7; tam sayının dörtte biri 5’tir.',['5','6','10','11']],
 [3,'b','Nüfusu 70.000 olan il belediyesinin 5393 encümeni için hangisi doğrudur?','İl belediyesi olduğu için 7 kişidir.','İl belediyesi olma ile nüfus eşiği alternatif koşullardır.',['Nüfus 100.000 altında olduğu için mutlaka 5 kişidir.','Nüfus ile encümen üyesi sayısı her durumda aynıdır.','Yalnız nüfus 750.000’i aşarsa encümen olabilir.','Her il belediyesi encümeni yalnız muhtarlardan oluşur.']],
 ],trueFalse:[
 [1,'b','Meclis her ayın ilk haftasında önceden kararlaştırılan günde toplanır.','true','Genel toplantı düzeni m.20.'],
 [2,'a','Karar yeter sayısı hesaplanırken yalnız katılanların salt çoğunluğuna bakılır; tam sayı alt sınırı yoktur.','false','Tam sayının dörtte biri alt sınırı ayrıca vardır.'],
 [3,'c','Tam sayı 21 ve ikinci toplantıya katılım 7 olduğunda dört kabul oyu genel karar için yeterlidir.','false','Tam sayı dörtte biri nedeniyle en az 6 gerekir.'],
 ],fillBlank:[
 [1,'b','Bütçe dışındaki belediye meclisi toplantılarının genel azami süresi ___ gündür.','5','Bütçe toplantısı 20 gündür.',['3','10','20']],
 [2,'c','Tam sayı 21 için dörtte birden az olmayan en küçük tam sayı ___.','6','21/4=5,25; yukarı yuvarlanır.',['4','5','7']],
 [3,'c','Tam sayısı 20, katılanı 12 olan geçerli meclis toplantısında genel karar için en az ___ kabul oyu gerekir.','7','Katılan çoğunluğu alt sınırdan daha büyüktür.',['5','6','11']],
 ],flashcard:[
 [1,'a','Yeter sayı kartı: toplantı ve karar','İlk toplantı tam sayının salt çoğunluğu; karar katılanların salt çoğunluğu ve tam sayının en az dörtte biri','Tek bir oran bütün soruyu çözmez.'],
 [2,'b','Encümen kartı: il belediyesi veya 100.000 üzeri','5393 rejiminde bu belediyelerde 7; diğerlerinde 5 kişi','Tam eşik ve eşik üstü farklıdır; büyükşehir özel rejimini ayır.'],
 [3,'c','İkinci toplantı kartı: 21 tam sayı, 7 katılım','Toplantı asgarisi 6 sağlanır; karar asgarisi de 6’dır.','Dört kabul oyu, katılan çoğunluğu olsa da tam sayı alt sınırını sağlamaz.'],
 ],recall:[
 [1,'b','Belediye meclisinin bütçe ve diğer toplantılarının genel azami gün sayılarını sırayla hatırla.','20 gün ve 5 gün','5393 m.20.'],
 [2,'c','Tam sayı 21, katılan 13 örneğinde neden altı yerine yedi kabul gerekir?','Katılanların salt çoğunluğu 7, dörtte bir alt sınır 6 olduğundan büyük koşul 7’dir.','İki koşul birlikte sağlanır.'],
 [3,'b','100.000 nüfuslu ilçe belediyesi ile 70.000 nüfuslu il belediyesinin encümenlerini karşılaştır.','5393’te ilki 5; il belediyesi olan ikincisi 7 kişidir.','İl belediyesi olma şartı nüfusla sınırlandırılmamıştır.'],
 ],compass:[
 [1,'a','Olağan ilk toplantının geçerliliğini kontrol edeceksin. Önce hangi sayıya bakarsın?','Tam üye sayısının salt çoğunluğuna','Katılan çoğunluğu karar hesabının parçasıdır.',['Yalnız kabul oyu sayısına','Yalnız muhtar sayısına','Yalnız nüfusun onda birine','Yalnız geçen yıl bütçesine']],
 [2,'b','Nüfusu düşük olduğu için bir il belediyesinin encümeni beş kişi yazılmıştır. Nasıl düzeltirsin?','İl belediyesi koşulunu esas alıp yedi kişi olarak değerlendiririm','İki koşul alternatiflidir.',['Nüfus altında bütün organları kaldırırım','5393’ü bütün büyükşehir özel organlarına aynen taşırım','Başkanı üye sayısından her durumda çıkarırım','Encümeni yalnız siyasi parti listesiyle kurarım']],
 [3,'c','Tam sayı 21, ikinci toplantı katılımı 7; dört kabul oyu karar sayılmıştır. Hangi kontrol eksiktir?','Tam üye sayısının dörtte biri alt sınırı','En az 6 kabul gerekir.',['Bütçe toplantısının yirmi gün sürmesi zorunluluğu','Nüfusun encümenle eşit olması','Bütün oyların vekâleten kullanılması','Yalnız ilk toplantı başkanının adı']],
 ]});

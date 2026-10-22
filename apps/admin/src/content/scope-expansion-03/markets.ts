import {pack,section} from './shared.ts';
const competition='https://openstax.org/books/principles-economics-3e/pages/8-2-how-perfectly-competitive-firms-make-output-decisions';
const monopoly='https://openstax.org/books/principles-economics-3e/pages/9-2-how-a-profit-maximizing-monopoly-chooses-output-and-price';
const oligopoly='https://openstax.org/books/principles-economics-3e/pages/10-2-oligopoly';
const differentiated='https://openstax.org/books/principles-economics-3e/pages/10-1-monopolistic-competition';
export const competitionSpec=pack('competition','Ekonomi','Tam rekabet, firma dengesi ve kapanma',
 'Tam rekabet · özgün modeller',competition,{
 a:section('Tam rekabet · fiyat ve marjinal karar','Fiyat alıcılığı ile marjinal dengeyi uygular.','Standart tam rekabette firma piyasa fiyatını veri alır; marjinal ve ortalama hasılat fiyata eşittir. İç optimumda yükselen marjinal maliyetin fiyatla kesişmesi incelenir; üretim veya kapanma ayrıca değerlendirilir.',competition),
 b:section('Kısa dönem · zarar ve kapanma','Değişken maliyetin karşılanması ile ekonomik kârı ayırır.','Kısa dönemde kaçınılamayan sabit maliyet vardır. Üretim hasılatı değişken maliyeti aşıyorsa zarar olsa da üretim daha az zarar getirebilir. Fiyat minimum ortalama değişken maliyetin altında ise standart modelde kapanılır; eşitlikte kayıtsızlık olabilir.',competition),
 c:section('Uzun dönem · giriş ve ekonomik kâr','Normal getiri ile sıfır ekonomik kârı ayırır.','Serbest giriş ve çıkış, standart uzun dönem rekabet dengesinde ekonomik kârı sıfıra yaklaştırır. Ekonomik maliyet fırsat maliyetini de içerir; sıfır ekonomik kâr, muhasebe kârının her durumda sıfır olması değildir.',competition),
}, {
 quiz:[
 [1,'a','Standart tam rekabette tek firma için hangi ilişki geçerlidir?','Fiyat = marjinal hasılat','Firma fiyat alıcısıdır.',['Fiyat = toplam maliyet','Fiyat = toplam hasılat','Marjinal hasılat = sabit maliyet','Fiyat = üretim miktarı']],
 [1,'b','Kısa dönemde kapanma kararında öncelikle hangi maliyetin karşılanması araştırılır?','Değişken maliyet','Kaçınılamayan sabit maliyet üretim durunca da sürer.',['Yalnız geçmişte ödenen maliyet','Yalnız fırsat maliyeti dışındaki tüm maliyet','Yalnız toplam sabit maliyet','Yalnız amortismanın nominal tarihi']],
 [1,'c','Sıfır ekonomik kâr ne anlama gelir?','Fırsat maliyetini içeren ekonomik maliyetin karşılanması','Normal getiri ekonomik maliyete dâhildir.',['Hiç satış yapılmaması','Bütün muhasebe gelirlerinin sıfır olması','Toplam maliyetin bulunmaması','Bütün çalışanların ücretsiz çalışması']],
 [2,'b','Hasılat 900, değişken maliyet 700, kaçınılamayan sabit maliyet 400’dür. Kısa dönemde hangi seçenek daha az zarar doğurur?','Üretmek: 200 zarar','Kapanmada zarar 400; üretimde 900−1100=−200.',['Kapanmak: 200 zarar','Üretmek: 400 zarar','Üretmek: 200 kâr','Kapanmak: sıfır zarar']],
 [2,'a','Fiyat 18, üretim 50, ortalama toplam maliyet 14 ise ekonomik kâr kaçtır?','200','(18−14)×50=200.',['4','50','700','900']],
 [2,'b','Fiyat 10 iken mümkün bütün üretim düzeylerinde ortalama değişken maliyet en az 12’dir. Standart kısa dönem kararı nedir?','Üretimi durdurmak','Fiyat minimum AVC’nin altındadır.',['Zarar hiç oluşmadığı için üretmek','Her durumda kapasiteyi iki katına çıkarmak','Sabit maliyeti hasılat saymak','Fiyatı toplam maliyete eşitlemek']],
 [2,'a','Bir ek birimin marjinal hasılatı 25, marjinal maliyeti 17’dir. Başka kısıt yoksa bu birimin kâra katkısı kaçtır?','8','25−17=8.',['17','25','42','−8']],
 [3,'b','I. Zarar eden firma her durumda hemen kapanmalıdır. II. Hasılat değişken maliyeti karşılıyorsa üretim zararı azaltabilir. III. Kapanınca kaçınılamayan sabit maliyet sürer. Hangileri doğrudur?','II ve III','Zarar ile kapanma ölçütü aynı değildir.',['Yalnız I','I ve II','I ve III','I, II ve III']],
 [3,'a','Standart iç optimumda P=MC eşitliği bulundu. Neden bu bilgi tek başına her koşulda üretim garantisi değildir?','Kapanma koşulu ve maksimum olma şartı da incelenir','Eşitlik gerekli marjinal ayrımdır; tüm karar değildir.',['Marjinal maliyet kavramı rekabette yoktur','Firma piyasayı tek başına belirler','Sabit maliyet her zaman sıfırdır','Fiyat her durumda negatiftir']],
 [3,'c','Serbest girişli standart rekabet piyasasında kalıcı ekonomik kârın girişle aşınmasının nedeni nedir?','Yeni firmaların arzı artırarak kâr olanaklarını azaltması','Uzun dönem uyarlama varsayımı verilmiştir.',['Girişin bütün talebi yok etmesi','Muhasebe maliyetlerinin zorunlu sıfırlanması','Fiyat alıcılığının monopol gücüne dönüşmesi','Fırsat maliyetinin tanımdan çıkarılması']],
 ],trueFalse:[
 [1,'a','Fiyat alıcısı firma için ek satışın hasılatı piyasa fiyatıdır.','true','Standart rekabet modelinde MR=P.'],
 [2,'b','Üretim durunca kaçınılamayan kısa dönem sabit maliyet otomatik olarak kaybolur.','false','Verilen modelde sabit maliyet sürer.'],
 [3,'c','Ekonomik kârın sıfır olması, normal getirinin karşılanmadığını göstermez.','true','Normal getiri ekonomik maliyete dâhildir.'],
 ],fillBlank:[
 [1,'a','Tam rekabet firması fiyatı ___ alır.','veri','Tek firma fiyat alıcısıdır.',['sınırsız belirleme yetkisiyle','toplam maliyet olarak','sabit miktar olarak']],
 [2,'a','Fiyat 16, ortalama maliyet 11, miktar 30 ise kâr ___ olur.','150','5×30=150.',['5','330','480']],
 [3,'b','Kısa dönem kapanma eşiğinde standart karşılaştırma minimum ortalama ___ maliyetle yapılır.','değişken','ATC ile başabaş ölçütü ayrıdır.',['toplam','sabit','batık']],
 ],flashcard:[
 [1,'a','Kart: Rekabet firmasının fiyatı','Piyasa fiyatını veri alır; MR=P.','Standart model ölçütüdür.'],
 [2,'b','Kart: Zarar mı, kapanma mı?','Zararın varlığı tek başına kapanma kararı değildir.','Değişken maliyet ve kaçınılamayan sabit maliyet ayrılır.'],
 [3,'c','Kart: Sıfır ekonomik kâr','Fırsat maliyetleri ve normal getiri karşılanmış olabilir.','Muhasebe kârıyla özdeş değildir.'],
 ],recall:[
 [1,'a','MR=P ilişkisinin rekabetteki nedenini açıkla.','Firma ek birimi veri piyasa fiyatından satar.','Fiyat alıcılığı esas alınır.'],
 [2,'b','Hasılat 600, değişken maliyet 450, sabit maliyet 250 ise üretim ve kapanma zararını bul.','Üretim 100, kapanma 250 zarar.','600−700=−100; üretim daha az zarar verir.'],
 [3,'c','Muhasebe kârı pozitifken ekonomik kâr nasıl sıfır olabilir?','Fark, hesaba katılan örtük fırsat maliyetlerini karşılıyor olabilir.','İki maliyet tanımı farklıdır.'],
 ],compass:[
 [1,'a','Rekabetçi firmanın ek birim kararını inceleyeceksin. Hangi iki değeri karşılaştırırsın?','Marjinal hasılat ve marjinal maliyet','Ek katkılar karşılaştırılır.',['Toplam gelir ve nüfus','Sabit maliyet ve yaş','Ürün adı ve tarih','Talep adı ve vergi kimliği']],
 [2,'b','Firma zarar ediyor ama hasılat değişken maliyeti aşıyor. Uygun inceleme hangisidir?','Üretim zararı ile kapanma zararını karşılaştırmak','Zarar tek başına karar verdirmez.',['Her zararda otomatik kapanmak','Sabit maliyeti yok sayarak kâr ilan etmek','Hasılatı maliyete eklemek','Üretimi her durumda sınırsız artırmak']],
 [3,'a','MC=P kesişimi var. Üretimi seçmeden önce hangi kontrol gerekir?','Maksimum koşulu ve kapanma alternatifini incelemek','Marjinal eşitlik tek başına yeterli değildir.',['Maliyetleri sıfır varsaymak','Fiyatı toplam hasılat saymak','Firmanın monopol olduğunu varsaymak','Bütçe dışındaki sepeti seçmek']],
 ]});

export const imperfectSpec=pack('imperfect','Ekonomi','Monopol, monopolcü rekabet ve oligopol',
 'Piyasa gücü · özgün karşılaştırmalar',monopoly,{
 a:section('Monopol · üretim ve fiyat','MR=MC ile talepte fiyat belirlemeyi ayırır.','Tek fiyatlı, azalan talebe sahip monopolde MR fiyattan düşüktür. İç optimumda uygun maksimum koşuluyla MR=MC üretimi belirler; fiyat talep eğrisinden okunur. Tek satıcılık talep ve maliyet kısıtını kaldırmaz.',monopoly),
 b:section('Monopolcü rekabet · farklılaştırma','Çok firma, farklı ürün ve girişin sonuçlarını ayırır.','Monopolcü rekabette çok firma farklılaştırılmış yakın ikameler sunar. Serbest giriş uzun dönemde ekonomik kârı aşındırabilir; ürün farklılaştırması tam rekabetteki homojenlikle aynı değildir.',differentiated),
 c:section('Oligopol · stratejik bağımlılık','Rakip tepkisi ve anlaşmayı birbirinden ayırır.','Oligopolde az sayıdaki önemli firma rakip kararlarını dikkate alır. Karşılıklı bağımlılık zorunlu anlaşma demek değildir; kartel işbirliği sürdürülemeyebilir. Verilen oyun tablosu sonuçları kendi kazançları üzerinden çözümlenir.',oligopoly),
}, {
 quiz:[
 [1,'a','Azalan talep eğrisiyle karşılaşan tek fiyatlı monopolde hangi ilişki beklenir?','Marjinal hasılat fiyattan düşüktür','Daha çok satmak için önceki birimlerin fiyatı da düşebilir.',['Marjinal hasılat her zaman fiyattan yüksektir','Marjinal hasılat her zaman toplam hasılata eşittir','Fiyat her durumda sıfırdır','Talep hiçbir sınır oluşturmaz']],
 [1,'b','Çok firma ve farklılaştırılmış yakın ikame ürünler hangi piyasa yapısını betimler?','Monopolcü rekabet','Homojen ürünlü tam rekabetten ayrılır.',['Tam rekabet','Saf monopol','Tek alıcılı monopson','Tek firmalı doğal monopol']],
 [1,'c','Oligopolün ayırt edici karar özelliği hangisidir?','Rakiplerin olası tepkilerinin dikkate alınması','Az sayıda önemli firma karşılıklı bağımlıdır.',['Her firmanın fiyatı tamamen veri alması','Tek satıcının bulunması','Ürün farklılaştırmasının her zaman yasak olması','Her firmanın bütün piyasa talebinden bağımsız olması']],
 [2,'a','Monopol için P=90−2Q ve sabit MC=30 verilmiştir. MR=90−4Q ve iç maksimum koşulları geçerliyse üretim kaçtır?','15','90−4Q=30 → Q=15.',['10','20','25','30']],
 [2,'a','P=90−2Q modelinde kârı ençoklaştıran Q=15 verilmiştir. Fiyat kaçtır?','60','Talepte P=90−30=60.',['15','30','45','90']],
 [2,'b','Monopolcü rekabette serbest giriş, standart uzun dönemde öncelikle hangi sonucu destekler?','Ekonomik kârın aşınmasını','Yeni yakın ikameler firma talebini etkiler.',['Bütün ürünlerin zorunlu homojen olmasını','Her firmada satışın sıfır olmasını','Giriş engellerinin otomatik mutlak olmasını','Her firmada fiyatın marjinal hasılata eşitlenmesini']],
 [2,'c','Oligopolde firmalar arasındaki karşılıklı bağımlılık için hangisi doğrudur?','Anlaşma olmadan da bulunabilir','Rakip tepkisini düşünmek anlaşma yaptığını kanıtlamaz.',['Yalnız yazılı kartel varsa vardır','Yalnız tek firma varsa vardır','Bütün firmalar aynı büyüklükteyse tamamen yok olur','Her durumda yasal bir fiyat anlaşmasıdır']],
 [3,'a','I. Monopol talep kısıtına tabidir. II. Tek fiyatlı azalan talepte MR<P olabilir. III. Monopol her maliyet düzeyinde kesin kâr eder. Hangileri doğrudur?','I ve II','Tek satıcılık kâr garantisi değildir.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 [3,'c','Rakibin iki seçeneğinin her birinde A’nın düşük fiyat kazancı yüksek fiyat kazancını aşıyor. A için hangi kavram uygundur?','Düşük fiyat baskın stratejidir','Rakibin seçimine bakılmaksızın daha yüksek kazanç verir.',['Yüksek fiyat baskın stratejidir','Her strateji aynı kazancı verir','Piyasa mutlaka tam rekabettir','A’nın karar vermesi olanaksızdır']],
 [3,'a','Monopolde MR=MC bulunan miktarda fiyat nasıl belirlenir?','Bu miktarın talep eğrisindeki fiyatından','MR eğrisindeki değeri fiyat diye okumak hatadır.',['Her durumda MR’ye eşitlenerek','Her durumda toplam maliyete eşitlenerek','Talep tamamen yok sayılarak','Miktar ile sabit maliyet toplanarak']],
 ],trueFalse:[
 [1,'c','Oligopolde rakiplerin kararları firma davranışını etkileyebilir.','true','Stratejik bağımlılık temel ayrımdır.'],
 [2,'a','Monopol olmak, firmanın talep ve maliyet kısıtından kurtulmasıdır.','false','İki kısıt da sürer.'],
 [3,'b','Monopolcü rekabette sıfır uzun dönem ekonomik kâr, ürünlerin mutlaka homojen olduğunu gösterir.','false','Ürün farklılaştırması sürebilir.'],
 ],fillBlank:[
 [1,'b','Çok firma ile ürün farklılaştırmasının birlikte bulunduğu model ___ rekabettir.','monopolcü','Tam rekabette standart ürün homojendir.',['tam','tek alıcılı','doğal monopol']],
 [2,'a','P=80−Q ve Q=20 verilirse fiyat ___ olur.','60','80−20=60.',['20','40','80']],
 [3,'c','Rakibin her tercihi altında daha iyi sonuç veren seçim ___ stratejidir.','baskın','Kazançlar tablodan karşılaştırılır.',['mutlaka işbirlikçi','mutlaka karma','yenik']],
 ],flashcard:[
 [1,'a','Kart: Monopolde iki aşama','Üretimi marjinal koşulla bul; fiyatı talepte oku.','MR ve fiyat farklı olabilir.'],
 [2,'b','Kart: Farklılaştırma','Yakın ikameler aynı ürün olmak zorunda değildir.','Monopolcü rekabetin ayırt edici unsurudur.'],
 [3,'c','Kart: Stratejik bağımlılık','Rakibin tepkisini dikkate alma; anlaşma zorunluluğu değil.','Kartel ayrı davranış biçimidir.'],
 ],recall:[
 [1,'c','Oligopolü tek satıcılı modelden ayıran firma ilişkisi nedir?','Birden çok önemli firma ve rakip tepkilerine bağlı kararlar.','Tek satıcıya indirgenmez.'],
 [2,'a','Monopolün fiyatını MR=MC noktasının MR değeri sanmak neden hatalıdır?','MR üretim kararında kullanılır; fiyat aynı miktarda talep eğrisinden bulunur.','Tek fiyatlı azalan talepte MR<P.'],
 [3,'b','Ürün farklılaştırması ile serbest giriş nasıl birlikte bulunabilir?','Firmalar yakın ama farklı ürün sunar; yeni rakipler kâr olanaklarını aşındırabilir.','Giriş ve ürün niteliği ayrı ölçütlerdir.'],
 ],compass:[
 [1,'c','Az sayıdaki önemli firmanın rakip tepkilerini planladığı örneği hangi yapıya yerleştirirsin?','Oligopol','Karşılıklı bağımlılık verilmiştir.',['Tam rekabet','Saf monopol','Tek alıcılı piyasa','Saf kamu malı']],
 [2,'a','Monopol için optimum Q bulundu; satış fiyatını seçeceksin. Hangi kaynağı kullanırsın?','Talep fonksiyonunda bu Q’nun fiyatını','MR değerini doğrudan fiyat saymazsın.',['Sabit maliyetin toplamını','Yalnız MR değerini','Firma sayısının karesini','Vergi kimlik numarasını']],
 [3,'c','Oyun tablosunda bir seçim rakibin tüm tercihlerinde daha çok kazandırıyor. Hangi inceleme uygundur?','Baskın strateji olarak tanımlamak','Sonuç tabloda verilmiştir; piyasa sonucunu ayrıca araştır.',['Sırf adı farklı diye seçimi elemek','Kazançları hiç karşılaştırmamak','Rakip tercihlerinden yalnız birini okumak','Bütün işbirliklerini otomatik istikrarlı saymak']],
 ]});

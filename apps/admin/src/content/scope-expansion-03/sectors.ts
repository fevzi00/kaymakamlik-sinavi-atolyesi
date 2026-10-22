import {pack,section} from './shared.ts';
const stats='https://veriportali.tuik.gov.tr/Bulten/Index?dil=1&p=Y%C4%B1ll%C4%B1k-Gayrisafi-Yurt-%C4%B0%C3%A7i-Has%C4%B1la-2025-58198';
const plan='https://www.sbb.gov.tr/kalkinma_planlari/';
export const sectorsSpec=pack('sectors','Türkiye’nin Sosyo-Ekonomik Yapısı','Sektörel yapı, göreli verimlilik ve plan göstergeleri','TÜİK ve SBB · yöntem ve varsayımsal tablolar',stats,{
 a:section('TÜİK yıllık GSYH · ekonomik faaliyet ayrımı','Katma değer payı ile istihdam payını ayırır.','Katma değer üretim değerinden ara tüketimin çıkarılmasıdır. Sektörün katma değer payı ile istihdam payı aynı gösterge değildir. Buradaki sayılar Türkiye’nin gerçekleşmiş değerleri değil özgün varsayımlardır. Aynı yıl ve kapsamda sektörün çalışan başına katma değerinin genel ortalamaya oranı, katma değer payının istihdam payına bölümüdür; çalışma saati ve fiyat etkileri ayrıca incelenir.',stats),
 b:section('Özgün tablolarda birim, fiyat ve payda kontrolü','Pay değişimini düzey değişimiyle karıştırmaz.','Toplam büyüyorsa sektörün payının azalması mutlak katma değerinin azaldığını zorunlu göstermez. Cari değer değişimi miktar büyümesi değildir; fiyat etkisi ayrılır. Dış ticaret açığı örneklerinde aynı dönem ve para birimiyle mal ihracatı eksi mal ithalatı kullanılır; bu fark tüm cari işlemler hesabına eşit sayılmaz.',stats),
 c:section('SBB On İkinci Kalkınma Planı; gösterge statüsü','Plan dönemi ve hedef/gerçekleşme ayrımını korur.','On İkinci Kalkınma Planı 2024–2028 dönemini kapsar. Tabloda gerçekleşme, tahmin ve hedef farklı bilgi statüleridir. Hedef geleceğe yönelik amaçtır; gerçekleştiğinin kanıtı değildir. Farklı referans yılları ve sınıflamalar doğrudan karşılaştırılmaz.',plan),
},{quiz:[
 [1,'a','Bir sektörün üretim değeri 900, ara tüketimi 550 birimdir. Katma değeri kaç birimdir?','350','900−550; sayılar varsayımsaldır.',['250','550','900','1450']],
 [1,'c','On İkinci Kalkınma Planı hangi dönemi kapsar?','2024–2028','Plan dönemi ile veri referans yılı farklıdır.',['2014–2018','2019–2023','2023–2027','2025–2029']],
 [1,'c','Bir plan tablosundaki 2028 hedefi için hangi ifade doğrudur?','Geleceğe yönelik amaç değeridir','Gerçekleşme olarak okunmaz.',['Kesinleşmiş geçmiş yıl sonucudur','Verinin yayın tarihiyle aynı şeydir','Otomatik gerçekleşme garantisidir','Bütün önceki yılların ortalamasıdır']],
 [2,'a','Aynı kapsam ve yılda bir sektör katma değerin %20’sini, istihdamın %40’ını oluşturuyor. Çalışan başına katma değerinin genel ortalamaya oranı kaçtır?','0,5','20/40; çalışma saati verimliliği iddiası değildir.',['0,2','0,4','2','4']],
 [2,'a','Katma değer payı %30, istihdam payı %15 olan varsayımsal sektörde göreli çalışan başına katma değer kaçtır?','2','30/15; genel ortalamanın iki katı.',['0,3','0,5','1','3']],
 [2,'b','Aynı para birimi ve dönemde mal ihracatı 240, ithalatı 300 birimdir. Mal ticareti dengesi kaçtır?','−60','240−300; cari işlemler toplamı değildir.',['60','240','300','540']],
 [2,'b','Önceki toplam katma değer 1000 ve sektör payı %20; sonraki toplam 1500 ve payı %18’dir. Sektörün mutlak katma değeri nasıl değişmiştir?','200’den 270’e artmıştır','Pay düşse de toplam yeterince büyümüştür.',['200’den 180’e düşmüştür','200’de sabit kalmıştır','270’ten 200’e düşmüştür','1000’den 1500’e artmıştır']],
 [3,'a','A ve B sektörlerinin katma değer payları sırasıyla %24 ve %36; istihdam payları %12 ve %36’dır. Aynı yıl/kapsamda A’nın çalışan başına katma değerinin B’ye oranı kaçtır?','2','A=24/12=2; B=36/36=1; oran2.',['0,5','1','1,5','3']],
 [3,'b','Bir sektörün cari katma değerinin %20 artması hangi sonucu tek başına kanıtlamaz?','Reel üretimin aynı oranda arttığını','Fiyat etkisi ayrılmalıdır.',['Cari parasal düzeyin yükseldiğini','Karşılaştırılan cari tutarın daha yüksek olduğunu','Nominal değerde artış bulunduğunu','Cari değer farkının pozitif olduğunu']],
 [3,'c','I. Referans yılı kontrol edilir. II. Hedef ve gerçekleşme ayrılır. III. Farklı sınıflamalı paylar her durumda doğrudan eşittir. Hangileri doğrudur?','I ve II','Sınıflama/kapsam da önemlidir.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 ],trueFalse:[
 [1,'c','Plan hedefi ile gerçekleşmiş istatistik aynı bilgi statüsünde değildir.','true','Hedef amaçtır.'],
 [2,'b','Bir sektörün toplam içindeki payı düşerse mutlak değeri mutlaka düşmüştür.','false','Toplam düzey de kontrol edilir.'],
 [3,'a','Aynı kapsamda katma değer payı/istihdam payı, çalışan başına katma değerin genel ortalamaya oranını verir.','true','Saat ve fiyat farklılıkları ayrıca incelenir.'],
 ],fillBlank:[
 [1,'a','Üretim 800, ara tüketim 500 ise katma değer ___ birimdir.','300','800−500.',['200','500','1300']],
 [2,'a','Katma değer payı %18 ve istihdam payı %30 ise göreli çalışan başına katma değer ___ olur.','0,6','18/30.',['0,3','1','1,67']],
 [3,'b','Mal ihracatı 180 ve ithalatı 220 olan örnekte mal ticareti dengesi ___ birimdir.','−40','180−220.',['40','180','400']],
 ],flashcard:[
 [1,'a','Kart: Katma değer','Üretim değeri − ara tüketim.','Üretimin tamamı değildir.'],
 [2,'a','Kart: Göreli gösterge','Aynı yıl ve kapsamda katma değer payı / istihdam payı.','Çalışan başına gösterge, saat başına değil.'],
 [3,'c','Kart: Tablo okuma kontrolü','Yıl, kapsam, birim, fiyat türü ve gerçekleşme/tahmin/hedef etiketi.','Önce göstergenin ne anlattığını belirle.'],
 ],recall:[
 [1,'c','On İkinci Planın dönemini hatırla.','2024–2028.','Tek yıllık gerçekleşme serisi değildir.'],
 [2,'a','Paylar %12 katma değer ve %24 istihdamsa göreli göstergeyi hesapla.','0,5.','12/24.'],
 [3,'b','Sektör payı azalırken mutlak düzey nasıl artabilir?','Toplam katma değer yeterince artarsa, daha küçük pay daha büyük bir düzeye uygulanır.','Pay ile düzeyi ayır.'],
 ],compass:[
 [1,'c','2028 hedefini sonuç tablosuna aktaracaksın. Hangi etiketi korursun?','Hedef','Gerçekleşmiş sonuç değildir.',['Gerçekleşme','Kesin geçmiş gözlem','Yayın tarihi','Önceki yılların ortalaması']],
 [2,'b','Sektörün payı düşmüş. Mutlak küçülme demeden önce neyi incelersin?','Toplam düzey ve sektörün hesaplanan mutlak değerini','Pay tek başına yetmez.',['Yalnız payın yönünü','Yalnız tablo başlığını','Yalnız sektör adının uzunluğunu','Yalnız yayın ayını']],
 [3,'a','İki sektörün çalışan başına göstergelerini karşılaştırıyorsun. Hangi yöntemi seçersin?','Aynı kapsamda her sektörün katma değer payını istihdam payına bölmek','Paydalar uyumlu olmalı.',['Katma değer paylarını tek başına karşılaştırmak','İstihdam paylarını tek başına toplamak','Farklı yılların paylarını rastgele bölmek','Hedef üretimi gerçekleşmiş istihdama koşulsuz bölmek']],
 ]});

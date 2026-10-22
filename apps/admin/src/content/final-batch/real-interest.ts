import {finalPack,section} from './shared.ts';
const url='https://www.tcmb.gov.tr/wps/wcm/connect/06084069-3751-44a3-ba98-fc5a65b908ba/Enflasyon_FiyatIstikrari.pdf?MOD=AJPERES';
export const realInterestSpec=finalPack('real-interest','Ekonomi','Reel getiri, beklenti ve gerçekleşme ayrımı','TCMB reel faiz çerçevesi · özgün satın alma gücü örnekleri',url,{
 a:section('Reel faiz formülü · aynı döneme ait oranlar','Yaklaşık fark hesabını tam satın alma gücü hesabından ayırır.','Vergi/masraf yok, tek dönem ve aynı dönem oranları varsayılır. Tam reel getiri r=(1+i)/(1+π)−1; i−π farkı yaklaşık hesaptır. Beklenen enflasyonla ex ante, gerçekleşmiş enflasyonla ex post reel getiri farklı olabilir. Nominal kazanç, satın alma gücünün mutlaka arttığını göstermez.',url),
 b:section('Özgün örnek · i=%32, gerçekleşmiş π=%20','Nominal tutarı fiyat düzeyiyle arındırır.','Anapara 120.000 TL; dönem sonu nominal tutar 158.400 TL. Başlangıç dönemi fiyatlarıyla karşılığı 132.000 TL, reel artış 12.000 TL ve %10’dur. Yaklaşık fark %12’dir; bu tam sonuç değildir. Aynı nominal oran ve beklenen %25 enflasyonla beklenen tam reel getiri %5,6 olur.',url),
 c:section('Özgün negatif örnek · i=%20, π=%25','Nominal pozitif ile reel negatif getiriyi birlikte değerlendirir.','1,20/1,25−1=−%4. Anapara 100 birim ise dönem sonu 120 nominal birim, başlangıç fiyatlarıyla 96 birimdir. Bu örnek güncel bir banka ürünü veya yatırım önerisi değildir.',url),
},{quiz:[
 [1,'a','Reel getiri nominal getiriden hangi etki arındırılarak elde edilir?','Fiyat düzeyindeki değişim','Satın alma gücü açısından ölçüm yapılır.',['Nüfusun tamamı','Bütün yatırım türlerinin adı','Bütün kamu kurumlarının bütçesi','Yalnız bankanın personel sayısı']],
 [1,'a','Faizden enflasyon oranını doğrudan çıkarmak hangi hesap türüdür?','Yaklaşık reel getiri hesabı','Tam oran, brüt getiri faktörlerinin bölümünden bulunur.',['Her oranda tam bileşik hesap','Zorunlu negatif getiri hesabı','Hukuki borç stoku sınırı','Döviz kuru garanti hesabı']],
 [1,'a','Ex ante reel getiri hesaplanırken hangi enflasyon oranı esas alınır?','Beklenen enflasyon','Gerçekleşmiş oran ex post hesabına ilişkindir.',['Yalnız geçmiş nüfus artışı','Yalnız bankanın büyüklüğü','Yalnız vergi tarifesi','Her durumda sıfır enflasyon']],
 [2,'b','Aynı dönemde nominal faiz %32, gerçekleşmiş enflasyon %20 ise tam reel getiri yüzde kaçtır?','10','1,32/1,20−1=0,10.',['5,6','12','20','32']],
 [2,'b','120.000 TL anapara, masrafsız tek dönemde %32 nominal faizle dönem sonunda kaç TL olur?','158.400','120.000×1,32.',['132.000','144.000','152.000','160.000']],
 [2,'b','Nominal dönem sonu tutarı 158.400 TL ve enflasyon %20 ise başlangıç fiyatlarıyla değer kaç TL’dir?','132.000','158.400/1,20.',['120.000','126.720','138.400','158.400']],
 [3,'b','Nominal faiz %32, aynı dönem beklenen enflasyon %25 ise tam beklenen reel getiri yüzde kaçtır?','5,6','1,32/1,25−1=0,056; gerçekleşmiş %20 örneğindeki %10 ile aynı değildir.',['7','10','12','25']],
 [3,'c','Nominal faiz %20 ve gerçekleşmiş enflasyon %25 olduğunda tam reel getiri hangisidir?','−%4','1,20/1,25−1=−0,04.',['−%5','%4','%5','%20']],
 [3,'c','100 birim anapara, %20 nominal faiz ve %25 enflasyon örneğinde hangisi doğrudur?','Nominal tutar 120, başlangıç fiyatlarıyla değer 96’dır.','Nominal artış varken satın alma gücü azalabilir.',['Nominal tutar 120, reel değer 120’dir.','Nominal tutar 100, reel değer 125’tir.','Nominal tutar 125, reel değer 100’dür.','Nominal tutar 96, reel değer 120’dir.']],
 ],trueFalse:[
 [1,'a','Nominal getirinin pozitif olması, reel getirinin de mutlaka pozitif olmasını gerektirmez.','true','Fiyat artışı nominal getiriyi aşabilir.'],
 [2,'b','%32 faiz ile %20 enflasyon örneğinde tam reel getiri %12’dir.','false','%12 yaklaşık fark; tam sonuç %10.'],
 [3,'a','Beklenen ve gerçekleşmiş enflasyon farklı olduğunda ex ante ve ex post reel getiri de farklı olabilir.','true','Aynı nominal oran iki farklı fiyat artışıyla arındırılır.'],
 ],fillBlank:[
 [1,'a','Gerçekleşmiş enflasyonla hesaplanan reel getiri, ___ reel getiridir.','ex post','Ex ante beklentiye dayanır.',['ex ante','salt nominal','sabit kamu']],
 [2,'b','%32 nominal faiz ve %20 enflasyonda tam reel getiri yüzde ___.','10','Brüt oranlar bölünür.',['5,6','12','32']],
 [3,'c','%20 nominal faiz ve %25 enflasyonda 100 birimin başlangıç fiyatlarıyla son değeri ___ birimdir.','96','120/1,25.',['95','100','120']],
 ],flashcard:[
 [1,'a','Satın alma gücü kartı: tam formül','r=(1+i)/(1+π)−1','Oranları aynı dönem ve ondalık biçimle kullan; vergi/masraf varsayımını belirt.'],
 [2,'b','Reel faiz kartı: %32 ve %20','Tam reel getiri %10; yaklaşık fark %12','Yaklaşımı tam sonuç diye yazma.'],
 [3,'c','Negatif reel kartı: %20 ve %25','Nominal artış %20; tam reel getiri −%4','Para tutarı artarken satın alma gücü düşebilir.'],
 ],recall:[
 [1,'a','Beklenen ve gerçekleşmiş enflasyonun bağlandığı iki reel getiri terimini hatırla.','Ex ante ve ex post','Sıra: beklenen → ex ante, gerçekleşmiş → ex post.'],
 [2,'b','158.400 TL’yi %20 fiyat artışından arındırmak için hangi işlemi yaparsın?','1,20’ye bölerek 132.000 TL bulurum.','Nominal tutardan yalnız 20 TL veya %20’sini çıkarmak değildir.'],
 [3,'b','Aynı %32 nominal oran için %25 beklenen, %20 gerçekleşmiş enflasyon sonuçlarını karşılaştır.','Beklenen tam reel getiri %5,6; gerçekleşmiş tam reel getiri %10','Beklenti ile sonuç farklıdır.'],
 ],compass:[
 [1,'a','Bir işlemde yalnız nominal kazanç gösterilip satın alma gücü arttı deniliyor. Neyi kontrol edersin?','Aynı dönemin fiyat artışıyla arındırılmış getiriyi','Nominal ile reel farklıdır.',['Yalnız bankanın logosunu','Yalnız hesabın açıldığı şehrin nüfusunu','Yalnız personel sayısını','Yalnız belediye encümenini']],
 [2,'b','%32−%20=%12 sonucu tam reel getiri diye yazılmıştır. Nasıl düzeltirsin?','Tam formülle %10 bulup %12’yi yaklaşık fark olarak belirtirim','İki hesap farklıdır.',['%12’yi bütün oranlarda değişmez sayarım','Enflasyonu iki kez faizle toplarım','1,32’yi 0,20’ye bölüp reel faiz derim','Faizi nüfus artışından çıkarırım']],
 [3,'a','Beklenen enflasyonla bulunan getiri kesin gerçekleşecek diye sunuluyor. Doğru yaklaşım hangisidir?','Beklentiye dayalı hesabı gerçekleşmiş sonuçtan ayrı etiketlemek','Model yatırım getirisi garantisi değildir.',['Bütün gerçekleşmiş verileri beklenti saymak','Enflasyon sapmasını yok saymak','Nominal oranı otomatik kamu garantisi saymak','Dönem farklarını hesaba katmadan oranları karıştırmak']],
 ]});

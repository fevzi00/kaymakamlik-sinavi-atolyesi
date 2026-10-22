import {finalPack,section} from './shared.ts';
const gdp='https://veriportali.tuik.gov.tr/Bulten/Index?dil=1&p=Y%C4%B1ll%C4%B1k-Gayrisafi-Yurt-%C4%B0%C3%A7i-Has%C4%B1la-2025-58198';
const labour='https://veriportali.tuik.gov.tr/Bulten/Index?dil=1&p=57996';
export const datedIndicatorsSpec=finalPack('dated-indicators','Türkiye’nin Sosyo-Ekonomik Yapısı','2025 verilerinde gösterge, referans yılı ve yayın tarihi','TÜİK 58198 ve 57996 · tarihli veri okuma',gdp,{
 a:section('TÜİK 58198 · 31 Ağustos 2026 yayını, 2025 referansı','Cari değer artışını reel büyümeden ayırır.','2025 bağımsız yıllık GSYH: zincirlenmiş hacim artışı %3,7; cari fiyatlı değer artışı %41,6. Kişi başına GSYH 18.103 ABD dolarıdır. Veriler bu yayın sürümüne bağlıdır; yıllık ve çeyreklik göstergeler karıştırılmaz.',gdp),
 b:section('TÜİK 57996 · 25 Mart 2026 yayını, 2025 referansı','Üç işgücü oranını ayrı adlandırır.','2025 yıllık işsizlik %8,3; istihdam %49,0; işgücüne katılma %53,5. İşsizlik bir önceki yıla göre 0,4 yüzde puan düşmüştür. Yayın yılı, gözlemin referans yılı değildir.',labour),
 c:section('Özgün gösterge alıştırmaları · tarihli veriden bağımsız sayılar','Yüzde puan, göreli değişim ve oran paydasını ayırır.','Varsayımsal A oranı %10’dan %8’e düşerse değişim −2 yüzde puan, göreli değişim −%20’dir. Varsayımsal 100 kişilik ilgili yaş nüfusunda 60 işgücü ve 6 işsiz varsa katılım %60; istihdam 54 kişi/%54; işsizlik 6/60=%10 olur. Ülkeye ait gerçek sayılar değildir.',labour),
},{quiz:[
 [1,'a','TÜİK’in 31 Ağustos 2026 tarihli 58198 sayılı yıllık GSYH bülteninin referans yılı hangisidir?','2025','Yayın ile ölçüm yılı farklıdır.',['2022','2023','2024','2026']],
 [1,'b','25 Mart 2026 tarihli 57996 sayılı bültende 2025 yıllık işsizlik oranı kaçtır?','%8,3','İstihdam ve katılım oranlarını aynı gösterge sanma.',['%3,7','%41,6','%49,0','%53,5']],
 [1,'a','58198 sayılı bültende 2025 reel büyümeyi temsil eden zincirlenmiş hacim artışı hangisidir?','%3,7','Cari fiyat artışı başka göstergedir.',['%8,3','%18,1','%41,6','%53,5']],
 [2,'a','58198 sayılı 2025 yıllık GSYH bülteninde %41,6 hangi değişimi ifade eder?','Cari fiyatlarla GSYH değerindeki artışı','Reel büyüme yerine kullanılmaz.',['Yıllık işsizlik oranını','Zincirlenmiş hacim büyümesini','İşgücüne katılma oranını','İstihdam edilen nüfus payını']],
 [2,'b','57996 sayılı bültende %49,0 ve %53,5 sırasıyla hangi göstergelerdir?','İstihdam oranı — işgücüne katılma oranı','İki farklı oran.',['İşsizlik — reel büyüme','İşgücüne katılma — istihdam','Cari büyüme — işsizlik','Reel büyüme — cari büyüme']],
 [2,'c','Varsayımsal oran %10’dan %8’e düşmüşse yüzde puan değişimi hangisidir?','−2 yüzde puan','8−10=−2; göreli yüzde değişim başka hesaptır.',['−%2 göreli değişim','−8 yüzde puan','−10 yüzde puan','−20 yüzde puan']],
 [3,'c','Aynı varsayımsal %10’dan %8’e düşüşün başlangıca göre göreli değişimi hangisidir?','−%20','(8−10)/10×100=−20.',['−%2','−%8','−%10','%20']],
 [3,'c','Varsayımsal ilgili yaş nüfusu 100, işgücü 60 ve işsiz 6 kişi olduğunda işsizlik oranı hangisidir?','%10','Payda işgücüdür: 6/60.',['%6','%54','%60','%94']],
 [3,'a','2025 yıllık reel GSYH artışı ve cari fiyatlı değer artışının farklı olması hangi yorumu destekler?','Fiyat etkisiyle hacim etkisinin aynı gösterge olmadığı','Bu fark tek başına TÜFE enflasyon oranı diye okunamaz.',['Reel ve cari göstergenin her durumda özdeş olduğu','Yayın yılının bütün verilerin ölçüm yılı olduğu','GSYH’nin yalnız işsiz sayısından oluştuğu','Her yıllık verinin yalnız tek çeyreği ölçtüğü']],
 ],trueFalse:[
 [1,'a','2026’da yayımlanan bir istatistik bülteni 2025 yılına ait gözlemleri sunabilir.','true','Referans ve yayın tarihini ayır.'],
 [2,'b','57996 sayılı bültendeki %53,5, 2025 yıllık istihdam oranıdır.','false','İşgücüne katılmadır; istihdam %49,0.'],
 [3,'c','%10’dan %8’e düşüş hem −2 yüzde puan hem de başlangıca göre −%20 göreli değişimdir.','true','Paydaları farklı iki ölçüm.'],
 ],fillBlank:[
 [1,'a','58198 sayılı bültende 2025 için kişi başına GSYH ___ ABD dolarıdır.','18.103','Kişi başına GSYH; farklı gelir göstergesini bunun yerine yazma.',['8.300','49.000','53.500']],
 [2,'b','57996 sayılı bültende işsizlikteki 0,4 azalış, göreli yüzde değil ___ cinsinden ifade edilir.','yüzde puan','Oran düzeyleri arasındaki fark.',['bin dolar','nominal gelir','kişi sayısı']],
 [3,'c','Varsayımsal nüfus 100, işgücü 60 ve işsiz 6 iken istihdam edilen kişi sayısı ___.','54','60−6.',['6','40','60']],
 ],flashcard:[
 [1,'a','Veri takvimi kartı: iki ayrı tarih','Referans yılı gözlemi; yayın tarihi açıklamayı gösterir.','Soruda belirtilen bülten sürümünü koru.'],
 [2,'c','Oran kartı: yüzde ile yüzde puan','%10→%8: −2 puan, başlangıca göre −%20','Fark ile oransal değişim ayrı hesaplanır.'],
 [3,'c','Payda kartı: varsayımsal 100/60/6','Katılım %60; istihdam %54; işsizlik %10','İşsizlik paydası tüm ilgili yaş nüfusu değil işgücüdür.'],
 ],recall:[
 [1,'a','Bir istatistiği gelecekte karıştırmamak için hangi iki tarih bilgisini saklamalısın?','Referans dönemi ve yayın tarihi/sürümü','Revizyonları ve yıllık/çeyreklik ayrımını da belirt.'],
 [2,'c','%10→%8 örneğinde neden −2 ile −20 sonuçları çelişmez?','İlki yüzde puan farkı, ikincisi başlangıca göre göreli yüzde değişimidir.','İki ölçü birimi farklıdır.'],
 [3,'c','Nüfus 100, işgücü 60, işsiz 6 modelindeki üç oranı paydalarıyla hatırla.','Katılım 60/100, istihdam 54/100, işsizlik 6/60','Sırasıyla %60, %54, %10.'],
 ],compass:[
 [1,'a','2026 yayın tarihi nedeniyle 2025 verisi 2026 sonucu diye yazılmıştır. Ne yaparsın?','Referans yılını yayın tarihinden ayrı düzeltirim','Sürümü koruyarak etiketi düzelt.',['Bütün yılları silerim','Yıllık veriyi otomatik tek aylık sayarım','Bülten numarasını faiz oranı sayarım','GSYH’yi belediye nüfusu kabul ederim']],
 [2,'a','Cari değer artışı %41,6, reel büyüme diye sunulmuş. Hangi düzeltme gerekli?','Cari fiyatlı değer ile zincirlenmiş hacim göstergesini ayırmak','Belirtilen sürümde reel artış %3,7.',['Her ikisini de işsizlik oranı yapmak','Her ikisini de kişi başına dolar saymak','Yayın tarihini fiyat artışı saymak','Yıllık göstergeyi yalnız son çeyreğe indirmek']],
 [3,'c','İşsiz 6 kişi, işgücü 60 ve ilgili nüfus 100 iken işsizlik %6 hesaplanmış. Nerede hata var?','İşsizlik oranının paydasında işgücü yerine nüfus kullanılmıştır.','Doğru oran 6/60=%10.',['İşsiz sayısı her durumda nüfusa eşittir.','İşgücü her durumda istihdam edilenlerle aynıdır.','Paydaya yalnız işsizler yazılmalıdır.','İşgücünden hiç işsiz çıkarılamaz.']],
 ]});

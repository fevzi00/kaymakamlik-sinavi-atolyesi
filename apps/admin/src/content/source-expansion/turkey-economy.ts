import { expansion } from './shared.ts';

export const turkeyEconomy = expansion('turkey-economy','Türkiye’nin Sosyo-Ekonomik Yapısı','Türkiye ekonomisinin dönemleri ve sanayileşme','economy',[
 ['early','PDF s.3–13; TCMB tarihçe','İzmir İktisat Kongresi; Merkez Bankasında kanun ile faaliyete başlama ayrımı.'],
 ['plans','PDF s.19–24','1963–1967 ilk plan, ithal ikamesi, 1980 ihracata yönelme; hedef/gerçekleşme ve sektör payı ayrımı. Güncel oran yoktur.'],
], {
 quiz:[
  [2,'early','1923 İzmir İktisat Kongresi’nin zamanlamasıyla ilgili aşağıdaki ifadelerden hangisi doğrudur?','Cumhuriyetin ilanından önce toplanmıştır.','Kongre Şubat–Mart 1923; Cumhuriyet ilanı Ekim 1923’tür.',['Cumhuriyetin ilanından sonra toplanmıştır.','İlk beş yıllık kalkınma planından sonra toplanmıştır.','İkinci Dünya Savaşı sırasında toplanmıştır.','1980 kararlarıyla aynı dönemde toplanmıştır.']],
  [2,'early','Merkez Bankasının kuruluş kanunu ile faaliyete başlaması hangi yıllarla doğru eşleştirilir?','Kanun: 1930; faaliyet: 1931','TCMB resmî tarihçesi kanunun 1930, faaliyetin 3 Ekim 1931 olduğunu ayırır.',['Kanun: 1923; faaliyet: 1924','Kanun: 1925; faaliyet: 1926','Kanun: 1931; faaliyet: 1930','Kanun: 1960; faaliyet: 1963']],
  [2,'plans','Birinci Beş Yıllık Kalkınma Planı’nın uygulama dönemi aşağıdakilerden hangisidir?','1963–1967','1960 teşkilatlanma süreci ile ilk planın uygulama dönemi ayrılır.',['1950–1954','1955–1959','1960–1964','1968–1972']],
  [2,'plans','Daha önce ithal edilen sanayi mallarının ülke içinde üretimine ağırlık verilmesi hangi sanayileşme stratejisidir?','İthal ikamesi','İthal malın yurt içi üretimle ikame edilmesi amaçlanır; ihracat odaklı stratejiyle aynı değildir.',['İhracata dönük sanayileşme','Yalnız hammadde ihracatı','Tam sermaye serbestisi','Sabit kur hedeflemesi']],
  [2,'plans','1980 sonrasında Türkiye’nin sanayileşme yönelimindeki değişim aşağıdakilerden hangisiyle en iyi ifade edilir?','İhracata ve dış pazarlara yönelişin güçlenmesi','Dönemler ideal tiplerdir; bütün eski araçların aynı anda tamamen kaybolduğu iddia edilmez.',['İthal ikamesinin ilk kez başlaması','Bütün dış ticaretin sona erdirilmesi','Bütün sanayi üretiminin tarıma dönüştürülmesi','Kalkınma planının ilk kez hazırlanması']],
  [3,'plans','Varsayımsal bir ekonomide sanayi üretimi 100’den 110’a, toplam üretim 400’den 500’e çıkmıştır. Sanayinin üretim payı nasıl değişmiştir?','Yüzde 25’ten yüzde 22’ye düşmüştür.','100/400 = %25; 110/500 = %22. Mutlak artış, payın artmasını zorunlu kılmaz.',['Yüzde 25’ten yüzde 27,5’e çıkmıştır.','Yüzde 20’den yüzde 22’ye çıkmıştır.','Yüzde 25’te sabit kalmıştır.','Yüzde 22’den yüzde 25’e çıkmıştır.']],
 ],
 trueFalse:[
  [2,'early','İzmir İktisat Kongresi Cumhuriyetin ilanından önce yapılmıştır.','true','1923’ün ilk ayları ile Ekim ayı ayrılır.'],
  [2,'early','Merkez Bankasının 1930 kuruluş kanunu ile 1931 faaliyete başlaması farklı olaylardır.','true','Kanuni kuruluş ve çalışma başlangıcı ayrı kayıtlardır.'],
  [2,'plans','Birinci Beş Yıllık Kalkınma Planı’nın uygulama dönemi 1963–1967’dir.','true','İkinci plan 1968–1972 dönemiyle karıştırılmaz.'],
  [2,'plans','İthal ikamesi, ithal malı yurt içinde üretmek yerine bütün üretimi durdurmayı amaçlar.','false','Yurt içi üretimle ikame hedeflenir.'],
  [2,'plans','1980 sonrası ihracata yöneliş ile önceki ithal ikameci yönelim aynı kavramdır.','false','Sanayileşmenin pazar yönelimi farklıdır.'],
  [3,'plans','Bir sektörün mutlak üretimi artarsa toplam üretimdeki payı da mutlaka artar.','false','Toplam üretim daha hızlı büyürse sektörün payı düşebilir.'],
 ],
 fillBlank:[
  [2,'early','İzmir İktisat Kongresi ____ yılında toplanmıştır.','1923','Cumhuriyet ilanından önceki dönemdir.',['1924','1925','1930']],
  [2,'early','Merkez Bankası kuruluş kanunu 1930, faaliyete başlama yılı ____dır.','1931','3 Ekim faaliyete başlama tarihidir.',['1924','1926','1963']],
  [2,'plans','İlk beş yıllık kalkınma planının uygulaması ____ yılında başlamıştır.','1963','DPT’nin 1960 kuruluş süreciyle aynı yıl değildir.',['1960','1968','1973']],
  [1,'plans','İthal malın yurt içi üretimle karşılanması ____ stratejisidir.','ithal ikamesi','Pazarın iç talep boyutu öne çıkar.',['ihracat kotası','sermaye serbestisi','kur çıpası']],
  [2,'plans','1980 sonrasında sanayileşmede ____ pazarlara yöneliş güçlenmiştir.','dış','İhracata dönük yönelimdir.',['yalnız kapalı iç','yalnız takas','yalnız yerel kamu']],
  [2,'plans','Bir sektöre ait pay, sektör üretiminin ____ üretime oranıdır.','toplam','Mutlak miktar ile oran farklıdır.',['yalnız önceki sektör','yalnız ihracat','yalnız bütçe']],
 ],
 flashcard:[
  [1,'early','1923: ekonomik yön arayışı','İzmir İktisat Kongresi, Cumhuriyet ilanından önce ekonomik kalkınmanın yönü üzerine toplandı.','Kongre hedefleri gerçekleşmiş bütün sonuçlarla özdeş değildir.'],
  [1,'early','TCMB: iki ayrı başlangıç','Kuruluş kanunu 1930’da kabul edildi; Banka 3 Ekim 1931’de faaliyete başladı.','Kanun tarihi ile çalışma başlangıcı karıştırılmaz.'],
  [1,'plans','İlk plan: 1963–1967','Birinci Beş Yıllık Kalkınma Planı bu dönemde uygulandı.','Eski PDF’deki “şu an dokuzuncu plan” ifadesi güncel bilgi olarak kullanılmaz.'],
  [1,'plans','İthal ikamesi: içeride üret','Daha önce ithal edilen ürünlerin ülke içinde üretimini geliştirme stratejisidir.','Bütün ithalatın fiilen sıfıra inmesi demek değildir.'],
  [1,'plans','1980 sonrası: dış pazara yönelme','Sanayileşmede ihracata ve dış pazarlara yöneliş güçlendi.','Bir dönem etiketi her politikanın aynı gün tamamen değiştiğini göstermez.'],
  [1,'plans','Miktar ve pay farklıdır','Sektör üretimi artarken toplam üretim daha hızlı artarsa sektörün payı düşebilir.','Payın paydasını kontrol et.'],
 ],
 recall:[
  [2,'early','İzmir Kongresi ile Cumhuriyet ilanının aynı yıl içindeki sırasını söyle.','Kongre önce, Cumhuriyet ilanı sonra.','1923’ün ilk ayları ve Ekim.'],
  [2,'early','TCMB kanun ve faaliyete başlama yıllarını hatırla.','1930 ve 1931.','İki olay farklıdır.'],
  [2,'plans','Birinci planın uygulama dönemini söyle.','1963–1967.','Teşkilatlanma yılıyla karıştırma.'],
  [1,'plans','İthal malları yerli üretimle karşılama stratejisinin adını hatırla.','İthal ikamesi.','İhracata dönük stratejiden ayrılır.'],
  [2,'plans','1980 sonrası sanayileşmenin pazar yönelimini söyle.','İhracata ve dış pazarlara yöneliş.','Dönemlendirme mutlak araç yokluğu iddiası değildir.'],
  [3,'plans','Sektör miktarı artarken payı nasıl düşebilir?','Toplam üretim daha hızlı artarsa.','Pay = sektör / toplam.'],
 ],
 compass:[
  [2,'early','Bir kronolojide İzmir İktisat Kongresi Cumhuriyet ilanından sonra gösterilmiş. Düzeltme hangisidir?','Kongre 1923’ün ilk aylarına, ilandan önceye konmalıdır.','Aynı yıl içindeki sıralama önemlidir.',['Kongre 1930’a taşınmalıdır.','Kongre 1963’e taşınmalıdır.','Kongre 1980’e taşınmalıdır.','Kongre 1924’teki halifelik kararıyla birleştirilmelidir.']],
  [2,'early','Bankanın çalışma başlangıcını soran karta kuruluş kanununun 1930 yılı yazılıyor. Doğru tercih hangisidir?','Faaliyete başlama için 1931 kullanılmalıdır.','Kanuni kuruluş ve faaliyete başlama ayrılır.',['Çalışma başlangıcı 1923’tür.','İki tarih 1960’a eşitlenmelidir.','Çalışma başlangıcı 1926’dır.','Her iki tarih 1963’tür.']],
  [2,'plans','“İlk plan 1960’ta uygulandı.” notu hazırlanıyor. Hangi kontrol gerekir?','Teşkilat kuruluşu ile 1963–1967 uygulama dönemi ayrılmalıdır.','Farklı kurumsal olaylar tekleştirilmiştir.',['İlk plan 1923’e taşınmalıdır.','İlk plan 1934 sanayi planıyla her bakımdan aynı sayılmalıdır.','İlk plan 1980’e taşınmalıdır.','Bütün planların yılı süresiz sayılmalıdır.']],
  [2,'plans','Daha önce ithal edilen tüketim mallarının yerli üretimi destekleniyor. Uygun strateji adı hangisidir?','İthal ikamesi','İç üretimin ithal malı karşılaması hedeflenir.',['İhracata dönük uzmanlaşma','Sermaye hesabı serbestisi','Sabit nominal kur çıpası','Enflasyon hedeflemesi']],
  [2,'plans','İthal ikameci dönem ile 1980 sonrası yönelim aynı başlıkta yazılmış. Hangi ayrım gerekir?','İç pazar ikamesi ile ihracata dönük yönelim ayrılmalıdır.','Pazar yöneliminin değişimi esastır.',['İhracat ve ithalat aynı akım sayılmalıdır.','Her iki dönem tamamen tarımsal sayılmalıdır.','Her iki dönem yalnız kur sistemi diye yazılmalıdır.','Sanayi stratejisi yalnız nüfus sayımıdır.']],
  [3,'plans','Sanayi 100’den 110’a, toplam üretim 400’den 500’e çıkıyor. Editör “sanayi payı arttı” diyor. Doğru düzeltme hangisidir?','Pay yüzde 25’ten yüzde 22’ye düştü.','Mutlak üretim artışı pay artışıyla aynı değildir.',['Pay yüzde 25’ten yüzde 27,5’e çıktı.','Pay yüzde 20’den yüzde 22’ye çıktı.','Pay yüzde 22’den yüzde 25’e çıktı.','Pay yüzde 25’te sabit kaldı.']],
 ],
});
turkeyEconomy.sections.early.url = 'https://www.tcmb.gov.tr/wps/wcm/connect/TR/TCMB%2BTR/Main%2BMenu/Banka%2BHakkinda/Tarihce/';

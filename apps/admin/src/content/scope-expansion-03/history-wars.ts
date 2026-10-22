import {pack,section,historyPdf} from './shared.ts';
const url=`Kullanıcı kaynağı: ${historyPdf}`;
export const ottomanSpec=pack('ottoman','Atatürk İlkeleri ve İnkılap Tarihi','Trablusgarp ve Balkan savaşları',historyPdf,url,{
 a:section('PDF s.2–3 · Trablusgarp','1911–1912 savaşı ve Uşi sonucunu tanır.','İtalya’nın Trablusgarp saldırısına Osmanlı gönüllü subaylarla direnişi destekledi. Mustafa Kemal Derne/Tobruk’ta görev yaptı. 1912 Uşi ile Trablusgarp/Bingazi İtalya’ya bırakıldı; On İki Ada’nın o aşamadaki geçici İtalyan idaresi sonraki egemenlik gelişmeleriyle karıştırılmaz.',url),
 b:section('PDF s.3–4 · Birinci Balkan Savaşı','Balkan ittifakı ve Londra sonucunu ayırır.','Karadağ, Sırbistan, Bulgaristan ve Yunanistan Osmanlı’ya karşı ittifak kurdu. 1913 Londra düzenlemesinde Midye-Enez sınırı ve Edirne kaybı vardır. Arnavutluk bağımsızlığını 1912’de ilan etti; Romanya ikinci savaşta yer aldı.',url),
 c:section('PDF s.5 · İkinci Balkan Savaşı','Paylaşım çatışması ve 1913 antlaşmalarını ayırır.','İkinci savaş paylaşım anlaşmazlığıyla Bulgaristan’a karşı gelişti; Osmanlı Edirne’yi geri aldı. 1913 İstanbul Osmanlı-Bulgaristan, Atina Osmanlı-Yunanistan ilişkisine; Bükreş Balkan devletleri arasındaki düzenlemeye aittir.',url),
}, {
 quiz:[
 [1,'a','Trablusgarp Savaşı’nın Osmanlı tarafındaki karşı devleti hangisidir?','İtalya','1911 saldırısı bağlamıdır.',['Bulgaristan','Romanya','Rusya','Yunanistan']],
 [1,'a','Trablusgarp Savaşı’nı sona erdiren 1912 antlaşması hangisidir?','Uşi','Londra ve İstanbul Balkan bağlamındadır.',['Londra','Bükreş','Atina','Kars']],
 [1,'b','Birinci Balkan ittifakındaki devletler arasında hangisi bulunmaz?','Romanya','Romanya ikinci savaşta yer aldı.',['Karadağ','Sırbistan','Bulgaristan','Yunanistan']],
 [2,'a','Mustafa Kemal’in Derne ve Tobruk faaliyetleri hangi savaş bağlamındadır?','Trablusgarp Savaşı','Çanakkale’deki görevlerle karıştırılmaz.',['Birinci Balkan Savaşı','İkinci Balkan Savaşı','Sakarya Muharebesi','Büyük Taarruz']],
 [2,'b','1913 Londra Antlaşması’ndaki Osmanlı sınır düzenlemesi hangisidir?','Midye-Enez hattı','Sonraki Edirne geri alımı ayrı aşamadır.',['Meriç’in Edirne geri alımı sonrası düzeni','Lozan Boğazlar rejimi','Ankara’nın Musul sınırı','Gümrü’nün Doğu sınırı']],
 [2,'c','1913 İstanbul Antlaşması’nın tarafları hangi seçenekte doğrudur?','Osmanlı — Bulgaristan','Atina antlaşmasının taraflarıyla karıştırılmaz.',['Osmanlı — Yunanistan','Osmanlı — Romanya','Türkiye — Fransa','TBMM — Ermenistan']],
 [2,'c','İkinci Balkan Savaşı’nda Osmanlı’nın geri aldığı önemli merkez hangisidir?','Edirne','1913 gelişmesidir.',['Selanik','Trablusgarp','Bingazi','Girit']],
 [3,'c','Bükreş ile 1913 İstanbul antlaşmalarını ayıran özellik hangisidir?','İlki Balkan devletleri, ikincisi Osmanlı-Bulgaristan arasındadır','İki ayrı taraf ve süreç söz konusudur.',['İkisi de Osmanlı-İtalya arasındadır','İkisi de TBMM-Fransa arasındadır','İlki 1936 Boğazlar düzenlemesidir','İkincisi yalnız 1926 Musul sorunudur']],
 [3,'a','Uşi’nin On İki Ada’ya ilişkin geçici düzeni için hangi uyarı uygundur?','O tarihteki geçici idare ile sonraki kesin egemenlik durumunu ayırmak','Farklı antlaşma ve dönemler karıştırılmaz.',['Geçici düzeni bugünkü statüyle özdeş saymak','Bütün adaları 1912’de aynı kalıcı sonuca bağlamak','Uşi’yi yalnız Balkan devletleri antlaşması saymak','Uşi’yi Lozan’ın başka adı saymak']],
 [3,'b','I. Arnavutluk bağımsızlığını 1912’de ilan etti. II. Edirne ikinci savaşta geri alındı. III. Londra, Uşi’den önce 1910’da imzalandı. Hangileri doğrudur?','I ve II','Londra 1913, Uşi 1912’dir.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 ],trueFalse:[
 [1,'a','Uşi, Trablusgarp Savaşı bağlamında 1912 tarihli antlaşmadır.','true','Savaş ve antlaşma eşleştirmesidir.'],
 [2,'c','Edirne’nin geri alınması Birinci Balkan Savaşı’nın Londra aşamasıdır.','false','İkinci savaş gelişmesidir.'],
 [3,'c','1913 Atina ve İstanbul antlaşmaları aynı karşı devletle yapılmıştır.','false','Yunanistan ve Bulgaristan ayrımı vardır.'],
 ],fillBlank:[
 [1,'a','Trablusgarp ve Bingazi Uşi sonucunda ___ bırakıldı.','İtalya’ya','1912 bağlamıdır.',['Bulgaristan’a','Romanya’ya','Sırbistan’a']],
 [2,'b','1913 Londra sınır hattı ___ olarak adlandırılır.','Midye-Enez','Sonraki Meriç düzeniyle ayrılır.',['Meriç','Brüksel','Moskova']],
 [3,'c','1913 İstanbul Antlaşması Osmanlı ile ___ arasında yapıldı.','Bulgaristan','Atina Yunanistan’ladır.',['Yunanistan','Fransa','Ermenistan']],
 ],flashcard:[
 [1,'a','Kart: Uşi’nin yeri','1912, Osmanlı-İtalya, Trablusgarp Savaşı.','Taraf/tarih/olay birlikte tutulur.'],
 [2,'b','Kart: Londra ve sınır','1913 Midye-Enez; Edirne kaybı aşaması.','Geri alım sonraki savaştadır.'],
 [3,'c','Kart: İstanbul ve Atina','1913 Bulgaristan ve Yunanistan antlaşmaları.','Aynı karşı devlet değildir.'],
 ],recall:[
 [1,'a','Derne/Tobruk ile Uşi’yi aynı tarihsel bağlama yerleştir.','Trablusgarp Savaşı ve 1912 sona erme süreci.','Muharebe ile antlaşma ayrılır.'],
 [2,'b','Edirne için Londra ve ikinci savaş aşamalarını ayır.','Londra’da kayıp; ikinci savaşta geri alım.','Kronoloji belirleyicidir.'],
 [3,'c','1913 Bükreş’e Osmanlı-İtalya antlaşması denmesi neden hatalıdır?','Balkan devletleri düzenlemesidir; Osmanlı-İtalya Uşi ayrı bağlamdır.','Taraf ve olay karıştırılmıştır.'],
 ],compass:[
 [1,'a','1912 Osmanlı-İtalya barışını sınıflandırıyorsun. Hangi adı seçersin?','Uşi','Trablusgarp bağlamıdır.',['Londra','Bükreş','Kars','Montrö']],
 [2,'c','Edirne geri alımı birinci savaşa yazılmış. Hangi düzeltme uygundur?','İkinci Balkan Savaşı aşamasına taşımak','Londra kaybı ile geri alım ayrıdır.',['Trablusgarp’a taşımak','Büyük Taarruz’a taşımak','Lozan’ın ekonomik maddesine taşımak','Kanal Cephesi’ne taşımak']],
 [3,'a','On İki Ada için geçici 1912 düzeninden güncel kesin statü çıkarılıyor. Ne yaparsın?','Sonraki antlaşmaları ayrı dönemler olarak incelemek','Geçici idare nihai statü değildir.',['Bütün dönemleri tek hüküm saymak','Uşi’yi 1939’a tarihlemek','Londra’yı İtalya antlaşması saymak','Bükreş’i Lozan’ın adı saymak']],
 ]});

export const worldWarSpec=pack('world-war','Atatürk İlkeleri ve İnkılap Tarihi','Birinci Dünya Savaşı ve Osmanlı cepheleri',historyPdf,url,{
 a:section('PDF s.9–10 · Kafkas ve Kanal','Taarruz amaçlarını ve kapanış gelişmelerini ayırır.','Kafkas harekâtı Rusya cephesiyle; Kanal harekâtı Süveyş ve İngiltere’nin ulaşım bağlantısıyla ilişkilidir. Brest-Litovsk 1918 Rusya’nın çekilişi bağlamındadır. Kaynaktaki tartışmalı kayıp sayıları sorulmaz.',url),
 b:section('PDF s.10 · Çanakkale','Boğazlar/Rusya’ya yardım amacı ile deniz-kara aşamalarını ayırır.','İtilafın Boğazları geçerek Rusya’ya yardım ve Osmanlı’yı savaş dışı bırakma amaçları vardır. 18 Mart 1915 deniz aşaması; Anafartalar ve Conkbayırı kara muharebeleri bağlamındadır. Tek olay bütün sonuçların tek nedeni sayılmaz.',url),
 c:section('PDF s.11 · Diğer cepheler','Irak ve müttefike yardım cephelerini ayırır.','Kutülamare başarısı Irak cephesindedir; bütün cephenin kalıcı başarıyla sonuçlandığı anlamına gelmez. Galiçya, Romanya, Makedonya müttefiklere yardım bağlamındadır; Suriye-Filistin ayrı cephedir.',url),
}, {
 quiz:[
 [1,'a','Süveyş ulaşım bağlantısını hedefleyen Osmanlı harekâtı hangi cephededir?','Kanal','Kafkas cephesinden ayrılır.',['Kafkas','Galiçya','Makedonya','Çanakkale']],
 [1,'b','18 Mart 1915 tarihi Çanakkale’nin hangi aşamasıyla ilişkilidir?','Deniz muharebeleri','Kara muharebeleriyle tarih özdeşlenmez.',['Sakarya savunması','Büyük Taarruz','Gümrü görüşmeleri','Ankara barışı']],
 [1,'c','Kutülamare hangi cephe bağlamındadır?','Irak','Başarı ile cephenin genel sonucu ayrılır.',['Kanal','Galiçya','Doğu Millî Mücadele','Batı Millî Mücadele']],
 [2,'b','Çanakkale harekâtında İtilaf devletlerinin amaçlarından biri hangisidir?','Boğazlar üzerinden Rusya’ya yardım ulaştırmak','Coğrafya ve müttefik ilişkisi belirleyicidir.',['Süveyş’i Rusya’ya devretmek','TBMM’yi 1921’de açmak','Hatay’ı 1939’da birleştirmek','Edirne’yi 1913’te geri almak']],
 [2,'a','Brest-Litovsk Antlaşması Osmanlı savaş cephelerinde hangi gelişmeyle ilişkilidir?','Rusya’nın 1918’de savaştan çekilişi','1912 Balkan antlaşması değildir.',['İtalya’nın Trablusgarp barışı','Fransa’nın 1921 Ankara barışı','Yunanistan’ın Mudanya ateşkesi','1936 Boğazlar düzeni']],
 [2,'c','Osmanlı’nın müttefiklere yardım amacıyla asker gönderdiği cephelerden biri hangisidir?','Galiçya','Anadolu savunma cephelerinden ayrılır.',['Çanakkale','Suriye-Filistin','Irak','Kanal']],
 [2,'b','Anafartalar ve Conkbayırı faaliyetleri hangi bağlamda birlikte değerlendirilir?','Çanakkale kara muharebeleri','18 Mart deniz aşaması ayrı tutulur.',['Trablusgarp deniz muharebeleri','Balkan antlaşmaları','Musul diplomatik konferansı','Lozan mali müzakereleri']],
 [3,'c','Bir muharebe zaferinden bütün cephenin kalıcı zaferle sonuçlandığı çıkarılıyor. Kutülamare bakımından hangi uyarı gerekir?','Muharebe sonucu ile sonraki genel cephe sonucunu ayırmak','İngiliz ilerleyişinin sonraki aşamaları vardır.',['Irak’ın hiç cephe olmadığını varsaymak','Her zaferi Lozan hükmü saymak','Kafkas ile Kanalı özdeş saymak','Bütün cepheleri aynı tarihte başlatmak']],
 [3,'a','I. Kanal Süveyş’le ilişkilidir. II. Kafkas Rusya cephesidir. III. Galiçya yalnız TBMM-Fransa diplomasisidir. Hangileri doğrudur?','I ve II','Galiçya müttefike yardım cephesidir.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 [3,'b','Çanakkale sonuçları anlatılırken “tek başına bütün dünya gelişmelerinin zorunlu nedeni” denmesi neden uygun değildir?','Çok etkenli sonuçları tek nedene indirgeyen kesin genellemedir','Kaynaktaki basitleştirmeler sınırlanır.',['Çanakkale’nin deniz aşaması hiç yoktur','Boğazların coğrafi etkisi bulunmaz','İtilaf ile Rusya’nın hiçbir ilişkisi yoktur','Kara muharebesi kavramı kullanılamaz']],
 ],trueFalse:[
 [1,'a','Kanal Cephesi Süveyş’le ilişkilidir.','true','Cephe amacı ayrımıdır.'],
 [2,'b','18 Mart deniz tarihi, bütün kara muharebelerinin aynı gün yapıldığını gösterir.','false','Aşamalar farklıdır.'],
 [3,'c','Kutülamare başarısı bütün Irak cephesinin kalıcı başarıyla sonuçlandığı anlamına gelmez.','true','Sonraki süreç ayrıca incelenir.'],
 ],fillBlank:[
 [1,'c','Kutülamare ___ cephesindedir.','Irak','Cephe adı ayrımıdır.',['Kanal','Galiçya','Makedonya']],
 [2,'a','Brest-Litovsk bağlamında savaştan çekilen büyük devlet ___dır.','Rusya','1918 gelişmesidir.',['İtalya','Yunanistan','Fransa']],
 [3,'b','Anafartalar ve Conkbayırı Çanakkale’nin ___ aşamasındadır.','kara','Deniz tarihinden ayrılır.',['yalnız deniz','mali','anayasal']],
 ],flashcard:[
 [1,'a','Kart: Kafkas ve Kanal','Rusya cephesi ile Süveyş amacı farklıdır.','Coğrafya belirleyicidir.'],
 [2,'b','Kart: Çanakkale aşamaları','Deniz muharebesi ve kara muharebesi ayrı süreçlerdir.','18 Mart tüm kara tarihleri değildir.'],
 [3,'c','Kart: Muharebe ile cephe','Bir muharebe başarısı genel cephe sonucunu tek başına belirlemez.','Kutülamare örneğiyle düşün.'],
 ],recall:[
 [1,'a','Kanal harekâtının ulaşım hedefini söyle.','Süveyş üzerinden İngiltere’nin bağlantısını kesmek.','Cephe amacı öğrenilir.'],
 [2,'b','18 Mart ile Anafartalar’ı nasıl ayırırsın?','Deniz aşaması ile kara muharebeleri.','Tarihsel aşamalar karıştırılmaz.'],
 [3,'c','Müttefike yardım cephelerinden ikisini söyle.','Galiçya, Romanya veya Makedonya.','Anadolu cephelerinden farklı bağlamdır.'],
 ],compass:[
 [1,'a','Süveyş hedefli harekâtı konu listesine ekleyeceksin. Hangi başlık uygundur?','Kanal Cephesi','Hedef bu cepheyi belirler.',['Kafkas','Galiçya','Sakarya','Balkan Antantı']],
 [2,'b','Kara muharebesi 18 Mart deniz olayına yazılmış. Nasıl düzeltirsin?','Deniz ve kara aşamalarını ayrı kaydetmek','Tek tarih bütün süreci anlatmaz.',['Bütün cepheleri kaldırmak','Deniz aşamasını Lozan saymak','Sakarya’yı 1915’e taşımak','Kanalı Hatay sorunu saymak']],
 [3,'c','Yerel zaferden tüm cephe için kesin sonuç çıkarılmış. Hangi kontrol gerekir?','Sonraki cephe gelişmeleriyle karşılaştırmak','Yerel muharebe sonucu yeterli değildir.',['Yalnız muharebe adını tekrar etmek','Bütün sonuçları tek tarihe bağlamak','Cepheyi diplomasiyle özdeşlemek','Kayıp sayısını kaynaksız kesinleştirmek']],
 ]});

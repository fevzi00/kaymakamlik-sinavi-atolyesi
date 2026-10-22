import {pack,section} from './shared.ts';
const url='https://www.csgb.gov.tr/Media/smle4xok/t%C3%BCrkiye-cumhuriyeti-anayasas%C4%B1.pdf';
export const personalSpec=pack('personal','Anayasa Hukuku','Kişinin hakları, özel hayat ve hak arama','Anayasa · seçilmiş kişisel haklar',url,{
 a:section('Anayasa m.17, 24–26','Bütünlük, inanç ve düşünce güvencelerini ayırır.','Vücut bütünlüğü, deneyde rıza, işkence yasağı ve düşünce/inanç açıklamaya zorlanmama korunur. Düşünceyi açıklama ve yayma ayrı bir hürriyettir; ilgili sınırlama rejimi ayrıca uygulanır.',url),
 b:section('Anayasa m.20–22, 34–35','Özel alan, haberleşme ve toplantı güvencelerini uygular.','Özel hayat, konut ve haberleşme için kanuni sebep ve usul güvenceleri vardır. Acil yetkili merci kararı hâkim onayına 24 saatte sunulur; maddelerin 48 saatlik karar koşulları ayrıca gözetilir. Toplantı silahsız/saldırısız ve ön izinsizdir; mülkiyet kamu yararıyla kanunen sınırlanır.',url),
 c:section('Anayasa m.36, 38','Hak arama ve ceza güvencelerini ayırır.','Adil yargılanma, suç ve cezada kanunilik, masumiyet ve cezanın şahsiliği korunur. Hukuka aykırı elde edilen bulgular delil olarak kabul edilemez; ölüm ve genel müsadere cezası verilemez.',url),
}, {
 quiz:[
 [1,'a','Anayasa’ya göre kişinin rızası olmadan hangi uygulama yapılamaz?','Bilimsel ve tıbbi deney','m.17 deneyde rızayı açıkça korur.',['Kanuni şartlarla kimlik tespiti','Usulüne uygun hâkim kararının tebliği','Kanuni şartlarda yargılama','Kesinleşmiş kararın usulüne uygun bildirimi']],
 [1,'c','Suçluluğu hükmen sabit olmayan kişinin suçlu sayılmaması hangi güvenceyle ilgilidir?','Masumiyet karinesi','m.38 hükmen sabit olmayı arar.',['Yetki genişliği','İdari vesayet','Vergide genellik','Kamu hizmeti imtiyazı']],
 [1,'b','Anayasa m.34’te toplantı hakkının başlangıç ilkesi hangisidir?','Silahsız ve saldırısız, önceden izin almadan düzenleme','Bildirim/usul ile ön izin aynı değildir.',['Her durumda önceden yargısal izin','Yalnız siyasi parti üyelerine tanıma','Her durumda silahlı toplantı serbestliği','Yalnız kamu personeline tanıma']],
 [2,'a','Bir kişi yalnız düşüncesini açıklamadığı için zorlanmaktadır. Öncelikle hangi anayasal güvence uygulanır?','Düşünce ve kanaatini açıklamaya zorlanmama','m.25 açıklamama özgürlüğünü de korur.',['Vergi oranı belirleme','Bütçe kabulü','Yerel idare kurma','Kamulaştırma bedeli']],
 [2,'b','Gecikmesinde sakınca bulunan hâlde m.21 kapsamında yetkili merci kararının hâkim onayına sunulması süresi nedir?','24 saat','48 saatlik hâkim kararı koşuluyla karıştırılmaz.',['12 saat','36 saat','48 saat','72 saat']],
 [2,'b','Mülkiyet hakkının sınırlanması için m.35’te birlikte belirtilen ölçütler hangileridir?','Kamu yararı ve kanun','Salt idari tercih yeterli değildir.',['Yalnız şirket talebi ve sözlü emir','Yalnız çoğunluk tercihi ve teamül','Yalnız yönetmelik ve özel çıkar','Yalnız bütçe açığı ve genelge']],
 [2,'c','Anayasa m.38’e göre hukuka aykırı elde edilen bulgular için kural nedir?','Delil olarak kabul edilemez','Bulguların yararlı bulunması kuralı kaldırmaz.',['Her durumda delil kabul edilir','Yalnız idare isterse kabul edilir','Yalnız dosya kalabalıksa kabul edilir','Sadece tanık sayısına göre kabul edilir']],
 [3,'c','I. Ceza sorumluluğu şahsidir. II. Genel müsadere cezası verilebilir. III. Ölüm cezası verilemez. Hangileri doğrudur?','I ve III','m.38 genel müsadereyi de yasaklar.',['Yalnız I','Yalnız II','II ve III','I, II ve III']],
 [3,'a','Düşünceye sahip olmak ile düşünceyi yaymak bakımından hangi ayrım doğrudur?','Açıklamaya zorlanmama ile açıklama/yayma hürriyeti ayrı güvencelerdir','m.25 ve 26 farklı boyutları düzenler.',['Her iki hak sadece kamu personeline aittir','Düşünce yalnız mahkeme izniyle oluşur','Açıklamama özgürlüğü bulunmaz','Yayma hürriyeti yalnız miras hukukudur']],
 [3,'b','Bir kamu birimi sırf veri bulunduğu için kişisel verilerin sınırsız işlenebileceğini ileri sürüyor. Anayasal karşılık nedir?','Kanuni hâl veya açık rıza ve koruma rejimi incelenmelidir','m.20 veriye sahip olmayı sınırsız yetki saymaz.',['Veriye sahip olan herkes sınırsız yetkilidir','Kişisel veri özel hayatla ilgisizdir','Koruma yalnız banknot bilgisi içindir','Veri toplamak kanun yerine geçer']],
 ],trueFalse:[
 [1,'a','Kişi dini inancını açıklamaya zorlanamaz.','true','m.24 açıklamama güvencesi tanır.'],
 [2,'b','Ön izinsiz toplantı hakkı bütün kanuni usul ve sınırlamaları kaldırır.','false','m.34’te sınır ve usul ayrıca vardır.'],
 [3,'c','Ceza sorumluluğu sırf aile bağı nedeniyle otomatik olarak başkasına aktarılır.','false','Şahsilik güvencesine aykırıdır.'],
 ],fillBlank:[
 [1,'c','Suçluluğu hükmen sabit olmayanı koruyan güvence ___ karinesidir.','masumiyet','m.38 güvencesidir.',['kesin kusur','idari yaptırım','karşılıklı suç']],
 [2,'b','Anayasa m.35 mülkiyet sınırlamasında ___ yararını arar.','kamu','Kanuni dayanak da gerekir.',['yalnız şirket','yalnız kişisel','yalnız ticari']],
 [3,'b','m.21’de acil yetkili merci kararı hâkim onayına ___ saat içinde sunulur.','24','Hâkimin karar süresi ayrı koşuldur.',['12','48','72']],
 ],flashcard:[
 [1,'a','Kart: Düşünce ve inanç','Açıklamaya zorlanmama da korunur.','Olumlu kullanımla sınırlı değildir.'],
 [2,'b','Kart: İzin ve usul','Toplantıda ön izin yokluğu kanuni usul yokluğu değildir.','m.34 ayrımıdır.'],
 [3,'c','Kart: Ceza güvenceleri','Kanunilik, şahsilik ve masumiyet ayrı güvencelerdir.','Birbirinin yerine kullanılmaz.'],
 ],recall:[
 [1,'a','Deneye rıza ile düşünce açıklamama hakkının ortak yönünü söyle.','Kişinin iradesini koruyan anayasal güvencelerdir.','Her biri kendi maddesiyle uygulanır.'],
 [2,'b','Ön izin yokluğu neden sınırsız toplantı yetkisi değildir?','Kanuni usul ve anayasal sınırlama sebepleri ayrıca vardır.','İzin ve usul ayrılır.'],
 [3,'c','Masumiyet ile cezanın şahsiliğini ayır.','İlki hüküm öncesi suçlu sayılmamayı; ikincisi sorumluluğun kişiye aitliğini korur.','Farklı güvencelerdir.'],
 ],compass:[
 [1,'a','Bir kişinin inancını açıklamadığı için zorlandığı dosyada hangi güvenceyi seçersin?','İnancını açıklamaya zorlanmama','m.24 somut olaya uyar.',['Vergi eşitliği','Yetki genişliği','İhale gizliliği','Bütçe yıllıklığı']],
 [2,'b','Konut aramasında yalnız aciliyet yazılmış. Hangi unsuru ayrıca kontrol edersin?','Kanuni yetki, yazılı emir ve hâkim onayı usulünü','Aciliyet bütün güvenceleri kaldırmaz.',['Sadece belge başlığını','Sadece memurun kıdemini','Sadece evin değerini','Sadece komşu sayısını']],
 [3,'c','Yararlı görüldüğü için hukuka aykırı bulgu delil sayılıyor. Uygun değerlendirme nedir?','m.38’deki delil yasağını uygulamak','Yararlılık hukuka aykırılığı gidermez.',['Faydalıysa her delili kabul etmek','Kanuniliği dosya kalabalığına bağlamak','Kararı miras hükmü saymak','Yargılama hakkını tamamen kaldırmak']],
 ]});

export const socialSpec=pack('social','Anayasa Hukuku','Sosyal ve ekonomik hakların özel güvenceleri','Anayasa · eğitim, çalışma, sendika ve güvenlik',url,{
 a:section('Anayasa m.42','Eğitim hakkı ve ilköğretim kuralını ayırır.','Eğitim/öğrenimden yoksun bırakmama esastır. İlköğretim tüm kız/erkek vatandaşlar için zorunlu, devlet okullarında parasızdır. Eğitim devlet gözetim ve denetimindedir; özel eğitim ihtiyacı için tedbir öngörülür.',url),
 b:section('Anayasa m.49, 51, 60','Çalışma, sendika ve sosyal güvenlik güvencelerini tanır.','Çalışma hak ve ödevdir. Sendika kuruluşunda ön izin aranmaz; üyelik veya ayrılmaya zorlanamaz. İşçi olmayan kamu görevlilerinin sendikal kapsamı kanunla özel düzenlenir. Sosyal güvenlik hakkı ve devletin teşkilat yükümlülüğü vardır.',url),
 c:section('Anayasa m.65','Kaynak sınırını amaç ve öncelikle birlikte yorumlar.','Devlet sosyal/ekonomik görevlerini amaçlarına uygun önceliklerle mali kaynak yeterliliği ölçüsünde yerine getirir. Bu hüküm görevlerin tümden yokluğu veya her hakkın her durumda reddedilmesi şeklinde genellenmez.',url),
}, {
 quiz:[
 [1,'a','Anayasa m.42’de devlet okullarındaki ilköğretim için hangi iki özellik birlikte bulunur?','Zorunlu ve parasız','Özel okul ücretleriyle aynı genelleme yapılmaz.',['İsteğe bağlı ve ücretli','Zorunlu ve her durumda ücretli','İsteğe bağlı ve yalnız erkeklere açık','Yalnız çalışanlara açık ve ücretli']],
 [1,'b','Anayasa m.49 çalışmayı nasıl niteler?','Herkesin hakkı ve ödevi','Hak ve ödev birlikte düzenlenir.',['Yalnız işverenin yetkisi','Yalnız bir siyasi ayrıcalık','Yalnız kamu personeli yükümlülüğü','Yalnız ekonomik yaptırım']],
 [1,'b','Sendika kurma hakkının başlangıç ilkesi hangisidir?','Önceden izin almaksızın kuruluş','Kanuni usuller ayrıca uygulanır.',['Her durumda Bakanlar Kurulu izni','Her durumda önceden yargı hükmü','Yalnız kamu kurumu kurabilmesi','Üyelerin zorla belirlenmesi']],
 [2,'b','Bir çalışan sendikadan ayrılmaya zorlanıyor. Hangi güvenceyle çatışır?','Sendika üyeliği ve ayrılmasında serbestlik','m.51 zorlamayı yasaklar.',['İhale ön yeterliği','Vergi matrahı','Anayasa teklif nisabı','Yetki genişliği']],
 [2,'a','Anayasa’ya göre eğitim ve öğretim hangi kamusal çerçevede yürütülür?','Devletin gözetim ve denetimi altında','Bu, her okulun kamu mülkiyetinde olması değildir.',['Yalnız ticari şirket gözetiminde','Devletin hiçbir denetimi olmaksızın','Yalnız siyasi parti denetiminde','Yalnız tüketici anketleriyle']],
 [2,'b','Sosyal güvenlik konusunda devletin anayasal görevi hangisidir?','Gerekli tedbirleri almak ve teşkilatı kurmak','m.60 hakkın kurumsal boyutunu düzenler.',['Her özel sözleşmeyi ceza hükmüne çevirmek','Bütün çalışanları tek sendikaya zorlamak','Her eğitim kurumunu kapatmak','Bütün vergi oranlarını sıfırlamak']],
 [2,'c','m.65’te mali kaynak yeterliliği hangi ölçütle birlikte düzenlenmiştir?','Görevlerin amaçlarına uygun öncelikler','Kaynak sınırı tek başına keyfî ret gerekçesi değildir.',['Amaçtan bağımsız idari tercihler','Bütün sosyal görevlerin kaldırılması','Her hizmete koşulsuz eşit kaynak ayrılması','Önceliklerin yargısal denetim dışında tutulması']],
 [3,'a','I. İlköğretim kız/erkek vatandaşlara zorunludur. II. Devlet okullarında parasızdır. III. Her özel okulun her hizmeti zorunlu parasızdır. Hangileri doğrudur?','I ve II','Üçüncü önerme hükmü genişletir.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 [3,'b','İşçi niteliği taşımayan kamu görevlilerinin sendikal haklarının kapsamı için hangi ifade doğrudur?','Hizmet niteliğine uygun kanuni düzenleme öngörülür','m.51 özel kapsam/istisna düzenlemesi tanır.',['Bütün haklar yalnız işveren bildirimiyle belirlenir','Her kamu görevlisi zorunlu tek sendikaya üyedir','Sendika kavramı kamu görevlilerinde hiç yoktur','Kapsam yalnız şirket ana sözleşmesiyle düzenlenir']],
 [3,'c','“Mali kaynak sınırlıdır; sosyal görevlerin hiçbiri yoktur” iddiasında hangi hata vardır?','Kaynak ölçütü görevleri ve amaçlarına uygun önceliği tümden ortadan kaldırmaz','m.65 birlikte yorumlanır.',['m.65 yalnız ceza sorumluluğunu düzenler','m.65 her ürünü ücretsiz kılar','Kaynak yeterliliği Anayasa’da hiç yoktur','Bütün sosyal görevler yabancı hukuka bırakılmıştır']],
 ],trueFalse:[
 [1,'a','Devlet okullarındaki ilköğretim anayasal olarak parasızdır.','true','m.42 hükmüdür.'],
 [2,'b','Sendika üyeliğinden ayrılmaya zorlamak serbestlik güvencesiyle bağdaşır.','false','m.51 zorlamayı dışlar.'],
 [3,'c','Kaynak yeterliliği yanında görev amaçlarına uygun öncelikler de gözetilir.','true','m.65’in birlikte koşullarıdır.'],
 ],fillBlank:[
 [1,'b','Çalışma herkesin hakkı ve ___dir.','ödevi','m.49 ikisini birlikte düzenler.',['yalnız ayrıcalığı','yargısal hükmü','ihale yetkisi']],
 [2,'a','Eğitim ve öğretim devletin gözetim ve ___ altında yapılır.','denetimi','Her kurumun kamu mülkiyeti şartı demek değildir.',['sınırsız şirket ortaklığı','özel kâr garantisi','seçim kampanyası']],
 [3,'c','Sosyal görevlerde amaçlara uygun öncelikler ve mali kaynakların ___ birlikte dikkate alınır.','yeterliliği','m.65 çerçevesidir.',['sınırsızlığı','mutlak eşit dağılımı','her durumda kullanılmaması']],
 ],flashcard:[
 [1,'a','Kart: İlköğretim güvencesi','Vatandaşlar için zorunlu; devlet okullarında parasız.','İki ölçüt ayrı korunur.'],
 [2,'b','Kart: Sendikal serbestlik','Kurma, üyelik ve ayrılmada serbestlik.','Zorlama kapsam dışıdır.'],
 [3,'c','Kart: Kaynak ve öncelik','Kaynak yeterliliği, görev amacına uygun öncelikle birlikte.','Görevlerin tümden yokluğu değildir.'],
 ],recall:[
 [1,'b','Çalışma hakkının m.49’daki çift niteliğini söyle.','Hak ve ödev.','Anayasal ifadedir.'],
 [2,'a','Devletin eğitim denetimi neden bütün okulların kamu mülkiyetinde olduğunu göstermez?','Denetim rejimi ile mülkiyet ayrı konulardır; özel okullar da düzenlenir.','m.42 özel okulu ayrıca tanır.'],
 [3,'c','Sosyal görevde bütçe gerekçesi nasıl değerlendirilmelidir?','Kaynak yeterliliğiyle görev amacı ve uygun öncelikler birlikte incelenir.','Tek ölçütlü genelleme yapılmaz.'],
 ],compass:[
 [1,'b','Çalışanı belirli sendikaya zorlayan dosyada hangi ölçüt uygulanır?','Sendikal üyelik serbestliği','Zorlama anayasal güvenceye aykırıdır.',['İhale fiyatı','Yetki genişliği','Bütçe gelir kodu','Monopol üretimi']],
 [2,'a','İlköğretim ücret sorusunda hangi ayrımı yaparsın?','Devlet okulu ile özel okul rejimini ayırmak','Parasızlık ifadesinin kapsamı korunur.',['Bütün okulları aynı şirket saymak','Zorunluluğu yalnız erkeklere bağlamak','Eğitim hakkını tümden kaldırmak','Mülkiyeti denetimle eşitlemek']],
 [3,'c','İdare kaynak yetersizliğiyle hiçbir öncelik incelememiş. Hangi kontrol eksiktir?','Görevin amacına uygun öncelik değerlendirmesi','m.65 kaynak yanında öncelik de arar.',['Görevlerin bütünüyle kaldırılması kararı','Kaynakların amaçtan bağımsız dağıtımı','Her hizmetin koşulsuz eşit miktarla finanse edilmesi','Bütün sosyal hakların yargı denetiminden çıkarılması']],
 ]});

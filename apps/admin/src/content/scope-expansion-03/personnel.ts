import {pack,section} from './shared.ts';
const url='https://www.csgb.gov.tr/Media/xmcphftj/657-say%C4%B1l%C4%B1-devlet-memurlar%C4%B1-kanunu.pdf';
export const personnelSpec=pack('personnel','İdare Hukuku','Memurun ödevleri, izin ve disiplin güvenceleri','657 · seçilmiş hükümler',url,{
 a:section('657 m.10, 11, 21, 27–29','Emir, şikâyet ve yasakları ayırır.','Memur hukuka aykırı gördüğü emri amirine bildirir; amirin yazılı ısrarındaki kural, konusu suç teşkil eden emri kapsamaz: suç emri hiçbir suretle yerine getirilmez. Şikâyet silsile yoluyla, şikâyet edilen amir atlanarak yapılır. Memurların grevi yasaktır; hediye isteme ve görevle bağlantılı menfaat amacıyla kabul yasağı bulunur. Kanuni özel istisnalar ayrıca incelenir.',url),
 b:section('657 m.102','Yıllık izin eşiklerini doğru uygular.','Hizmeti bir yıldan on yıla kadar, on yıl dahil, olanların yıllık izni 20 gün; on yıldan fazla olanların 30 gündür. Zorunlu hallerde gidiş-dönüş için en çok ikişer gün eklenebilir. Bu kesit mazeret/hastalık izinlerinin tümünü kapsamaz.',url),
 c:section('657 m.125, 130','Disiplin yaptırımları ve savunmayı ayırır.','Uyarma, görev ve davranışta daha dikkatli olmanın yazılı bildirilmesi; kınama, kusurlu olduğunun yazılı bildirilmesidir. Aylıktan kesme brüt aylıktan 1/30–1/8; kademe ilerlemesinin durdurulması 1–3 yıl ilerlemenin durmasıdır. Savunma hakkı tanınmadan disiplin cezası verilemez; savunma için verilen süre 7 günden az olamaz.',url),
},{quiz:[
 [1,'b','657 m.102 uyarınca hizmeti tam on yıl olan memurun yıllık izin süresi kaç gündür?','20','On yıl ilk aralığa dahildir.',['10','15','25','30']],
 [1,'c','Görev ve davranışlarında daha dikkatli olması gerektiğinin yazılı bildirildiği disiplin cezası hangisidir?','Uyarma','Kınamanın kusur bildiriminden ayrılır.',['Kınama','Aylıktan kesme','Kademe ilerlemesinin durdurulması','Devlet memurluğundan çıkarma']],
 [1,'a','657’nin genel kuralına göre memurun grev hakkı bakımından hangisi doğrudur?','Grev yasaktır','Sendika üyeliği ile grev farklıdır.',['Her memur için sınırsız grev mümkündür','Yalnız sözlü bildirimle grev mümkündür','Amirin izni bütün grev yasağını kaldırır','Grev sadece yıllık izinde zorunludur']],
 [2,'a','Amir konusu suç oluşturan emirde yazılı olarak ısrar etmiştir. Memur ne yapmalıdır?','Emri yerine getirmemelidir','Yazılı ısrar suç emrini hukuka uygun yapmaz.',['Emri yerine getirip sorumluluktan kurtulmalıdır','Emri mutlaka yerine getirmelidir','Emri başka memura ileterek uygulatmalıdır','Emri yalnız mesai dışında yerine getirmelidir']],
 [2,'a','Memur doğrudan amirini şikâyet edecektir. Genel silsile kuralında nasıl hareket edilir?','Şikâyet edilen amir atlanır','Şikâyet yolunun özel güvencesidir.',['Şikâyet mutlaka yalnız şikâyet edilene yapılır','Şikâyet edilen amirin ön onayı zorunludur','Şikâyet hakkı bu halde ortadan kalkar','Yalnız yıllık izin sırasında şikâyet mümkündür']],
 [2,'c','657 m.125’te aylıktan kesme hangi aralıkta tanımlanır?','Brüt aylığın 1/30–1/8’i','Net aylık veya farklı oran değildir.',['Net aylığın 1/30–1/8’i','Brüt aylığın 1/2–3/4’ü','Net aylığın 1/2–3/4’ü','Brüt aylığın tamamı']],
 [2,'c','Disiplin savunması için verilen süre bakımından hangisi doğrudur?','Yedi günden az olamaz','Yedi gün alt sınırdır; mutlaka tam yedi gün değildir.',['Her durumda en çok üç gündür','Her durumda tam bir gündür','Savunma süresi verilmesi yasaktır','Her durumda en çok beş gündür']],
 [3,'b','Hizmeti on yıl altı ay olan bir memurun m.102 kapsamındaki yıllık izin süresi kaç gündür?','30','On yıldan fazladır; mazeret izni değildir.',['10','15','20','25']],
 [3,'c','Kınama ile uyarma arasındaki kanuni tanım farkı hangisidir?','Kınama kusurun, uyarma daha dikkatli olunması gereğinin yazılı bildirimidir','İkisi de yazılıdır, bildirilen nitelik farklıdır.',['Uyarma yalnız sözlü, kınama yalnız mali cezadır','İkisi de aylığı tamamen keser','Kınama zorunlu olarak memuriyetten çıkarır','Uyarma kademe ilerlemesini üç yıl durdurur']],
 [3,'a','I. Suç emri yazılı olsa da yerine getirilmez. II. Şikâyet edilen amir atlanır. III. Yazılı emir her türlü cezai sorumluluğu kaldırır. Hangileri doğrudur?','I ve II','Yazılı emir suç fiiline bağışıklık sağlamaz.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 ],trueFalse:[
 [1,'b','Tam on yıllık hizmet yıllık izin bakımından 20 günlük gruptadır.','true','On yıl dahil.'],
 [2,'a','Amirin yazılı ısrarı konusu suç olan emri yerine getirmeyi zorunlu kılar.','false','Suç emri yerine getirilmez.'],
 [3,'c','Yedi günlük savunma alt sınırı, daha uzun süre verilemeyeceği anlamına gelmez.','true','Alt sınır üst sınır değildir.'],
 ],fillBlank:[
 [1,'b','Hizmeti on yıldan fazla olan memurun yıllık izni ___ gündür.','30','m.102 eşiğidir.',['10','15','20']],
 [2,'c','Kademe ilerlemesinin durdurulması ___ yıl aralığında ilerlemeyi durdurur.','1–3','m.125 tanımıdır.',['1–5','3–7','5–10']],
 [3,'a','Silsileyle şikâyette şikâyet edilen amir ___.','atlanır','İlgili kişi şikâyetin zorunlu ilk mercii değildir.',['önceden onay verir','tek merci olur','nihai yargıç olur']],
 ],flashcard:[
 [1,'b','Kart: Yıllık izin eşiği','1–10 yıl, on dahil: 20 gün. On yıldan fazla: 30 gün.','Diğer izin türleri ayrı.'],
 [2,'c','Kart: İki yazılı bildirim','Uyarma: dikkatli ol. Kınama: kusurlusun.','Sözlü-yazılı ayrımı değil.'],
 [3,'a','Kart: Yazılı emir sınırı','Suç emri, yazılı ısrarla da uygulanamaz.','Yazılı talimat mutlak sorumsuzluk yaratmaz.'],
 ],recall:[
 [1,'c','Savunma süresinin alt sınırı kaç gündür?','7 gün.','Savunma hakkı tanınır.'],
 [2,'b','Tam on yıl ile on yıl bir günün yıllık izin sürelerini ayır.','20 gün ve 30 gün.','Eşik kapsayıcılığı önemlidir.'],
 [3,'a','Suç emri ile diğer hukuka aykırı emir için neden aynı yazılı ısrar sonucu kurulamaz?','Suç emri hiçbir suretle uygulanmaz; genel yazılı ısrar kuralı onu kapsamaz.','Özel kanuni istisnalar ayrıca kontrol edilir.'],
 ],compass:[
 [1,'c','Savunma için dört gün verildi. Hangi ölçütü kontrol edersin?','En az yedi günlük savunma süresini','Alt sınır karşılanmaz.',['En çok üç günlük süreyi','Her durumda iki günlük süreyi','Savunma isteme yasağını','Cezanın savunmadan önce zorunlu verilmesini']],
 [2,'b','Yıllık izin hesabında hizmet tam on yıl. Hangi grubu seçersin?','20 günlük grubu','On yıl dahildir.',['30 günlük grubu','15 günlük grubu','10 günlük grubu','İzin hakkı olmayan grubu']],
 [3,'a','Yazılı emir suç fiili istiyor. Uygun tercih hangisidir?','Emri yerine getirmemek','Yazılılık suç fiilini meşrulaştırmaz.',['Emri uygulayıp bütün sorumluluğu amire bırakmak','Emri başka personele uygulatmak','Mesai dışında emri uygulamak','Emri uygulayıp sonradan izin istemek']],
 ]});

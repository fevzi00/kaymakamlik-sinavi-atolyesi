import {finalPack,section} from './shared.ts';
const url='https://ekap.kik.gov.tr/EKAP/Vatandas/KurulKararGoster.aspx?KararId=63764bb7dbaaa2cea2d7e8debf7d94fd02b7811f65ad3b6534ab6054ed9355e4';
export const procurementRemediesSpec=finalPack('procurement-remedies','İdare Hukuku','4734 başvurularında merci, süre ve karar türü','4734 m.54–57 · 19.08.2026 Kurul kararında aktarılan hükümler',url,{
 a:section('4734 m.54–55 · 2026/UH.I-2135','İdareye şikâyet ile Kuruma itirazen şikâyeti ayırır.','Şikâyet idareye, itirazen şikâyet Kamu İhale Kurumuna yapılır; dava öncesi tüketilmesi zorunlu idari başvuru yollarıdır. İdareye şikâyet, farkına varma/varılması gereken tarihi izleyen günden itibaren 21/b–c ihalelerde 5, diğer hallerde 10 gün içinde ve sözleşme imzalanmadan önce yapılır. İlan/doküman özel süreleri bu genel olay sorularının dışındadır.',url),
 b:section('4734 m.55–57 · 2026/UH.I-2135','Karar, bildirim, itiraz ve yargısal kontrol aşamalarını ayırır.','İdare şikâyet üzerine 10 günde gerekçeli karar alır; kararı izleyen 3 günde bildirim yapılır. Süresinde karar alınmazsa karar verme süresinin bitiminden, alınan karar uygun bulunmazsa bildirimden sonra 10 günde Kuruma itirazen şikâyet yapılabilir. Kurum nihai kararı mahkemede dava konusu edilebilir. İptal, düzeltici işlem ve ret farklı sonuçlardır; giderilebilir ve kesinti gerektirmeyen aykırılıkta düzeltici işlem söz konusudur.',url),
},{quiz:[
 [1,'a','4734 kapsamında şikâyet başvurusunun ilk muhatabı hangisidir?','İhaleyi yapan idare','İtirazen şikâyetin muhatabı Kurumdur.',['Kamu İhale Kurumu','Sayıştay','MGK','İl genel meclisi']],
 [1,'a','İtirazen şikâyet başvurusu hangi kuruma yöneltilir?','Kamu İhale Kurumu','Şikâyet ile itirazen şikâyet mercileri ayrıdır.',['İlçe seçim kurulu','Kamu Denetçiliği Kurumu','Danıştay Genel Kurulu','Meslek odası']],
 [1,'a','21/b ve 21/c ihalelerinde genel idareye şikâyet süresi kaç gündür?','5','Farkına varılması gereken tarihi izleyen gün ve sözleşme öncesi koşulları saklıdır.',['3','7','10','15']],
 [2,'a','Açık ihale usulündeki olağan işlem için, özel ilan/doküman rejimi dışında genel şikâyet süresi kaç gündür?','10','21/b–c dışındaki genel rejimdir.',['3','5','15','30']],
 [2,'b','İdarenin şikâyet üzerine gerekçeli karar alma süresi kaç gündür?','10','Karar alma süresi ile bildirim süresi farklıdır.',['3','5','7','20']],
 [2,'b','İdarece alınan şikâyet kararının bildirim süresi, karar tarihini izleyen kaç gündür?','3','Bildirim süresini karar için verilen 10 günle karıştırma.',['5','7','10','15']],
 [3,'b','İdare şikâyet üzerine süresinde karar almamıştır. Genel itirazen şikâyet süresinin başlangıcı hangisidir?','İdarenin karar verme süresinin bitimi','Karar verilmediği durumda var olmayan bildirimi bekleme kuralı yoktur.',['Her durumda ihale sözleşmesinin bitişi','Her durumda gelecek mali yılın başı','Yalnız yeni belediye seçimi','Yalnız şikâyetçinin yeniden dilekçe yazdığı tarih']],
 [3,'b','Aykırılık idarece düzeltilebiliyor ve ihale sürecinin kesintiye uğratılması gerekmiyorsa hangi karar türü uygundur?','Düzeltici işlem belirlenmesi','Giderilebilir aykırılık ile iptal koşulları ayrıdır.',['Her durumda ihalenin iptali','Başvuru sahibinin ceza mahkûmiyeti','Meclisin feshi','Bütün sözleşmelerin otomatik uzatılması']],
 [3,'b','Kurumun şikâyetle ilgili nihai kararına karşı genel yargısal kontrol yolu hangisidir?','Mahkemede dava konusu edilmesi','m.57 yargısal incelemeyi düzenler; aynı Kurula sınırsız yeniden başvuru değildir.',['Kurum kararının hiçbir yargı denetimine tabi olmaması','Kararın yalnız muhtar tarafından kaldırılması','İdarenin her nihai kararı sınırsız değiştirmesi','MGK’nin kararı temyiz etmesi']],
 ],trueFalse:[
 [1,'a','Şikâyet ve itirazen şikâyet, 4734’ün dava öncesi tüketilmesi zorunlu idari başvuru yollarıdır.','true','m.54 genel başvuru rejimi.'],
 [2,'a','Genel idareye şikâyet, sözleşme usulüne uygun olarak imzalandıktan sonra aynı başlangıç koşullarıyla yapılır.','false','Genel şikâyet sözleşme imzalanmasından önce yapılır.'],
 [3,'b','Karar alma, karar bildirimi ve itirazen şikâyet süreleri tek bir üç günlük süre değildir.','true','10 günlük karar, 3 günlük bildirim ve genel 10 günlük itiraz aşamalarını ayır.'],
 ],fillBlank:[
 [1,'a','4734’te ilk şikâyet idareye, itirazen şikâyet ise ___ yapılır.','Kamu İhale Kurumuna','Başvuru merciini belirle.',['MGK’ye','ilçe seçim kuruluna','köy ihtiyar heyetine']],
 [2,'b','İdare, şikâyet başvurusu üzerine ___ gün içinde gerekçeli karar alır.','10','Kararın bildirim süresi ayrıca 3 gündür.',['3','5','30']],
 [3,'b','İdarenin süresinde alınan kararı uygun bulunmazsa bildirimi izleyen genel ___ günlük sürede Kuruma başvurulur.','10','Özel başvuru rejimleri bu sorunun dışındadır.',['3','5','60']],
 ],flashcard:[
 [1,'a','Başvuru kartı: iki merci','Şikâyet → ihaleyi yapan idare; itirazen şikâyet → Kamu İhale Kurumu','Mahkeme kontrolü daha sonraki farklı aşamadır.'],
 [2,'a','Süre kartı: 21/b–c ve diğerleri','Genel idareye şikâyette 5 gün ve 10 gün; sözleşme öncesi','İlan/doküman özel rejimlerini bu özete otomatik dahil etme.'],
 [3,'b','Sonuç kartı: giderilebilir aykırılık','Süreç kesintisi gerekmeksizin giderilebiliyorsa düzeltici işlem; her aykırılık zorunlu iptal değildir.','Koşulları ve ret sebeplerini ayrıca incele.'],
 ],recall:[
 [1,'a','Şikâyet ile itirazen şikâyetin muhataplarını sırayla hatırla.','İhaleyi yapan idare; Kamu İhale Kurumu','4734 m.54.'],
 [2,'b','İdarenin gerekçeli karar ve bildirim sürelerini ayrı ayrı hatırla.','Karar için 10 gün; kararı izleyen bildirim için 3 gün','Aşama ayrımı.'],
 [3,'b','İdare kararsız kaldığında ve olumsuz kararı bildirdiğinde itiraz başlangıçlarını karşılaştır.','İlkinde karar verme süresinin bitimi; ikincide kararın bildirimi','Genel itirazen şikâyet süresi 10 gündür.'],
 ],compass:[
 [1,'a','İhale sürecinin olağan işlemine karşı ilk başvuru hazırlanıyor. Hangi merciyi seçersin?','İhaleyi yapan idareye şikâyet','Özel doğrudan başvuru rejimleri bu olayın dışındadır.',['Doğrudan MGK’ye başvuru','Köy muhtarına temyiz','İlçe seçim kuruluna ihale itirazı','Meslek kuruluşuna bütçe itirazı']],
 [2,'a','21/b ihalesine ilişkin genel şikâyette süre 10 gün yazılmış. Nasıl düzeltirsin?','Genel 5 günlük süreyi ve sözleşme öncesi koşulunu kontrol ederim','Farkına varma tarihini izleyen gün esastır.',['Her ihaleyi 60 gün kabul ederim','Bildirim yapılmasını önemsiz sayarım','Sözleşme sonrasını sınırsız ilk başvuru kabul ederim','İlan özel rejimini bütün işlemlere uygularım']],
 [3,'b','İdare karar vermediği için süresiz beklenmesi öneriliyor. Ne yaparsın?','Karar verme süresinin bitiminden sonraki genel itiraz süresini izlerim','Başlangıç için var olmayan bildirim aranmaz.',['Hiçbir başvuru süresinin bulunmadığını yazarım','Her dosyayı bütçe görüşmesine bırakırım','Kurum nihai kararını kesin yargı hükmü sayarım','Karar yokluğunu bütün ihale işlemlerinin iptali kabul ederim']],
 ]});

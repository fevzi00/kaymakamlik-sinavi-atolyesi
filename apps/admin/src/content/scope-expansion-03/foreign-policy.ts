import {pack,section,historyPdf} from './shared.ts';
const mfa='https://www.mfa.gov.tr/ataturk-doneminde-turk-dis-politikasi.tr.mfa?v=1.0.12';
const straits='https://www.mfa.gov.tr/turk-bogazlari.tr.mfa';
const hatay='https://atam.gov.tr/hatayin-anavatana-katilisi/';
export const foreignSpec=pack('foreign','Atatürk İlkeleri ve İnkılap Tarihi','Cumhuriyet dönemi dış politika ve sınır sorunları',historyPdf,mfa,{
 a:section('PDF s.69–70 · Musul ve Milletler Cemiyeti; MFA karşılaştırması','Lozan sonrası sorunları ve tarihsel üyeliği ayırır.','Musul sorunu Lozan sonrasında ayrıca ele alındı; 1926 Ankara Türkiye-İngiltere-Irak sınır süreciyle ilişkilidir. Türkiye Milletler Cemiyetine 1932’de katıldı. Aynı ad taşıyan 1921 Ankara-Fransa belgesi ayrı tutulur.',mfa),
 b:section('PDF s.71–72 · Bölgesel paktlar ve Montrö; MFA Boğazlar','Balkan/Sadabat paktları ile Boğazlar rejimini ayırır.','Balkan Antantı 1934 Türkiye-Yunanistan-Yugoslavya-Romanya; Sadabat 1937 Türkiye-İran-Irak-Afganistan bağlamındadır. Montrö 20 Temmuz 1936’da imzalandı; ticari geçiş ilkesi Türkiye’nin güvenliğiyle dengelenir. Savaş gemisi rejimi bütün gemilere koşulsuz taşınmaz.',straits),
 c:section('PDF s.72 hatalı tarih ayıklaması · ATAM Hatay','Hatay Devleti ve Türkiye’ye katılma aşamalarını ayırır.','Hatay Devleti 1938, Türkiye’ye katılış 1939’dadır. Atatürk 1939 katılışını görememiştir. Notta yazan 30 Nisan katılış tarihi kullanılmaz; karar, diplomatik düzenleme ve fiilî devir tarihleri ayrı incelenir.',hatay),
}, {
 quiz:[
 [1,'a','Türkiye Milletler Cemiyetine hangi yıl katılmıştır?','1932','Tarihsel üyelik sorusudur.',['1923','1926','1934','1936']],
 [1,'b','Montrö Boğazlar Sözleşmesi’nin imza yılı hangisidir?','1936','İmza ile sonraki yürürlük/onay ayrılır.',['1923','1932','1934','1937']],
 [1,'c','Hatay’ın Türkiye’ye katılması hangi yıldadır?','1939','1938 Hatay Devleti aşamasıdır.',['1921','1923','1936','1938']],
 [2,'b','1934 Balkan Antantı üyeleri arasında hangisi bulunmaz?','Bulgaristan','Dört üye Türkiye, Yunanistan, Yugoslavya, Romanya’dır.',['Türkiye','Yunanistan','Yugoslavya','Romanya']],
 [2,'b','1937 Sadabat Paktı için doğru taraf grubu hangisidir?','Türkiye, İran, Irak, Afganistan','Balkan Antantıyla farklı coğrafi gruptur.',['Türkiye, Yunanistan, Yugoslavya, Romanya','Türkiye, Fransa, İngiltere, İtalya','Türkiye, Bulgaristan, Sırbistan, Karadağ','Türkiye, Almanya, Japonya, İtalya']],
 [2,'a','1926 Ankara Antlaşması öncelikle hangi sorunla ilişkilidir?','Musul ve Irak sınırı','1921 Fransa sürecinden ayrılır.',['Boğazların 1936 rejimi','1912 Trablusgarp','Hatay Devleti’nin 1938 kuruluşu','Gümrü’nün 1920 Doğu harekâtı']],
 [2,'c','Hatay Devleti’nin kuruluşu ile Türkiye’ye katılış için doğru sıra hangisidir?','1938 → 1939','İki aşama bir olay günü değildir.',['1939 → 1938','1921 → 1923','1932 → 1934','1936 → 1937']],
 [3,'b','Montrö’de ticaret gemilerinin geçiş ilkesinden hangi sonuç çıkarılamaz?','Bütün savaş gemilerinin her koşulda sınırsız geçebileceği','Gemi türü ve koşullar farklıdır.',['Geçiş rejiminin yeniden düzenlendiği','Türkiye güvenliğinin gözetildiği','Boğazların stratejik önem taşıdığı','Lozan rejiminden sonraki belge olduğu']],
 [3,'a','I. Milletler Cemiyeti üyeliği 1932. II. Balkan Antantı 1934. III. Montrö 1936. Olayların zaman sırası hangisidir?','I → II → III','1932,1934,1936 sıralamasıdır.',['III → II → I','II → I → III','I → III → II','II → III → I']],
 [3,'c','Atatürk’ün Hatay sürecindeki rolü ile 1939 katılışı nasıl birlikte değerlendirilir?','Politikasının rolü incelenir; katılışı hayattayken gördüğü söylenmez','1938 ölüm yılı ile 1939 olay ayrılır.',['1939 kararını bizzat imzaladığı kesin kabul edilir','Hatay Devleti ile katılış aynı tarih sayılır','Bütün süreç yalnız 1921’de tamamlanmış sayılır','1939, Montrö imza yılı kabul edilir']],
 ],trueFalse:[
 [1,'b','Balkan Antantı ile Sadabat aynı taraf grubundan oluşmaz.','true','Balkan ve doğu/güney grupları farklıdır.'],
 [2,'c','Hatay Devleti’nin 1938 kuruluşu, 1939 katılışla aynı aşamadır.','false','Kuruluş ve katılış ayrılır.'],
 [3,'b','Ticaret gemisi geçiş ilkesini bütün savaş gemilerine koşulsuz aktarmak doğru değildir.','true','Rejim farklı koşullar içerir.'],
 ],fillBlank:[
 [1,'a','Türkiye’nin Milletler Cemiyeti üyeliği ___ yılındadır.','1932','Tarihsel üyelik bilgisidir.',['1926','1934','1936']],
 [2,'b','Montrö Sözleşmesi 20 Temmuz ___ tarihinde imzalanmıştır.','1936','İmza tarihidir.',['1923','1934','1937']],
 [3,'c','1938 Hatay Devleti aşamasını, ___ yılında Türkiye’ye katılış izler.','1939','Notun hatalı gün bilgisi kullanılmaz.',['1921','1936','1937']],
 ],flashcard:[
 [1,'a','Kart: Musul belgesi','1926 Ankara, Irak sınırı; 1921 Fransa belgesinden ayrı.','Ad tek başına yeterli değildir.'],
 [2,'b','Kart: Paktların coğrafyası','Balkan Antantı Balkan grubu; Sadabat İran/Irak/Afganistan grubu.','Türkiye ikisindedir.'],
 [3,'c','Kart: Hatay iki yıl','1938 devlet; 1939 katılış.','Karar ve devir günleri ayrıca doğrulanır.'],
 ],recall:[
 [1,'a','1932, 1934 ve 1936 için birer dış politika olayı söyle.','Milletler Cemiyeti, Balkan Antantı, Montrö.','Kronolojik ayrımlardır.'],
 [2,'b','Balkan Antantı ile Sadabat’ın üye gruplarını ayır.','İlki Yunanistan/Yugoslavya/Romanya; ikincisi İran/Irak/Afganistan, Türkiye her ikisinde.','Coğrafi çerçeve farklıdır.'],
 [3,'c','Hatay olaylarında “1938’de bütün süreç bitmişti” iddiası neden eksiktir?','Devlet kuruluşu ile 1939 Türkiye’ye katılış farklı aşamalardır.','Sonraki olay atlanmıştır.'],
 ],compass:[
 [1,'a','1926 Ankara başlığını hangi dosyaya koyarsın?','Musul ve Irak sınırı','1921 Fransa dosyasından ayrılır.',['Trablusgarp','Çanakkale','Balkan Savaşı','Gümrü']],
 [2,'c','Notta Hatay katılış günüyle devlet kuruluşu karışmış. Önce ne yaparsın?','1938 kuruluş ve 1939 katılışı ayrı olaylar olarak doğrulamak','Hatalı gün bilgisi ezberletilmez.',['İki aşamayı tek tarihe zorlamak','1939’u Montrö imzası saymak','Hatay’ı Balkan Antantı üyesi saymak','Katılışı Lozan günü saymak']],
 [3,'b','Ticaret rejiminden savaş gemisine sınırsız geçiş sonucu kurulmuş. Uygun kontrol nedir?','Gemi türü ve antlaşmanın ayrı koşullarını incelemek','Tek ilke tüm rejimi açıklamaz.',['Gemi türünü önemsiz saymak','Bütün geçişleri aynı yapmak','Montrö’yü Uşi saymak','Pakt üyelerini kıyı devleti saymak']],
 ]});

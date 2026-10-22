import { expansion } from './shared.ts';

export const judicialReview = expansion('judicial-review','İdare Hukuku','İdari yargı: dava türleri ve denetim sınırı','admin',[
 ['types','2577 sayılı Kanun m.2/1; PDF s.25 ve 64','İptal ve tam yargı davaları; idari sözleşme uyuşmazlıkları.'],
 ['limits','2577 sayılı Kanun m.2/2; Çıtlak PDF s.18','Hukuka uygunluk denetimi, yerindelik yasağı ve idare yerine karar verememe.'],
], {
 quiz:[
  [2,'types','2577 sayılı Kanun’a göre bir idari işlemin hukuka aykırılığı nedeniyle iptali için açılan dava türü aşağıdakilerden hangisidir?','İptal davası','İşlemin hukuka uygunluğunun incelenip iptali istenir; yalnız zarar giderimi talebinden ayrılır.',['Tam yargı davası','Ceza davası','Hesap yargılaması','Özel hukuk alacak davası']],
  [2,'types','İdari eylem nedeniyle doğrudan ihlal edilen kişisel hakkın ve uğranılan zararın giderilmesi için açılan idari dava türü hangisidir?','Tam yargı davası','İptalden farklı olarak kişisel hak ihlalinin giderimi esastır.',['İptal davası','Soyut norm denetimi','Seçim itirazı','Hesap yargılaması']],
  [2,'types','2577 m.2’ye göre iptal davasında aşağıdaki işlem unsurlarından hangileri hukuka uygunluk bakımından incelenir?','Yetki, şekil, sebep, konu ve maksat','Beş unsur hukukilik denetiminin çerçevesini oluşturur.',['Yalnız sebep ve konu','Yalnız şekil ve maksat','Yalnız işlem tarihi ve imza sayısı','Yalnız kamu yararı ve bütçe miktarı']],
  [2,'limits','İdari yargı denetiminin kapsamıyla ilgili hangi ifade doğrudur?','Hukuka uygunluk denetimi yapılır; yerindelik denetimi yapılamaz.','Mahkeme idari tercihin uygunluğunu kendi tercihine göre yeniden kurmaz.',['Yalnız yerindelik denetimi yapılır.','Mahkeme idare yerine bütün hizmet planını seçer.','Takdir yetkisi varsa hiçbir hukukilik denetimi yapılamaz.','Mahkeme idarenin her kararını gerekçesiz onaylar.']],
  [3,'types','Kamu hizmeti için yapılan idari sözleşmeden kaynaklanan uyuşmazlıklar hakkında 2577 m.2’deki hangi ayrım önemlidir?','Tahkim öngörülen imtiyaz sözleşmesi uyuşmazlıklarının istisna tutulması','Kanun bu istisnayı açıkça ayırır; bütün kamu sözleşmeleri aynı rejimde sayılmaz.',['Bütün idari sözleşmelerin otomatik ceza davası olması','Bütün sözleşmelerin hiç denetlenememesi','Bütün uyuşmazlıkların köy derneğinde görülmesi','Tahkim kaydının hiçbir etkisinin olmaması']],
  [3,'limits','İdari mahkemenin hukuka aykırılığı tespit ettikten sonra idarenin takdir yetkisini kaldıracak biçimde onun yerine işlem kurması hangi sınırla ilgilidir?','İdari eylem ve işlem niteliğinde karar verememe','Mahkeme hukukilik denetimini idarenin yönetim işlevini üstlenmeye dönüştüremez.',['Sadece mahkemenin coğrafi yetkisi','Sadece davacı vatandaşlığı','Sadece dava dilekçesinin kâğıt türü','Sadece imtiyazcının kuruluş yılı']],
 ],
 trueFalse:[
  [1,'types','İptal ve tam yargı davaları aynı talep ve aynı hukuki işlev olarak tanımlanmalıdır.','false','İşlemin iptali ile kişisel hak ihlalinin giderimi ayrıdır.'],
  [2,'types','İptal davasında işlemin yetki, şekil, sebep, konu ve maksat unsurları incelenebilir.','true','2577 m.2’deki beşli ayrımdır.'],
  [2,'types','İdari eylemlerden kaynaklanan kişisel hak ihlalleri tam yargı davasına konu olabilir.','true','Tam yargı yalnız idari işlemlere özgü değildir.'],
  [2,'limits','İdari yargı, hukuka uygunluk denetimi yerine sınırsız yerindelik denetimi yapar.','false','Yerindelik denetimi yasaktır.'],
  [3,'types','Tahkim şartı içeren imtiyaz sözleşmelerinin uyuşmazlıkları, m.2’deki istisna araştırılmadan tüm idari sözleşmelerle eşitlenebilir.','false','Tahkim istisnası ayrıca değerlendirilir.'],
  [2,'limits','Takdir yetkisi, yetkinin hukuka uygun kullanılıp kullanılmadığı yönünden denetimi dışlamaz.','true','Hukukilik denetimi ile tercihi mahkemece değiştirme farklıdır.'],
 ],
 fillBlank:[
  [1,'types','İşlemin hukuka aykırılık nedeniyle ortadan kaldırılmasını isteyen dava ____ davasıdır.','iptal','Zarar gideriminden farklı talep söz konusudur.',['tam yargı','ceza','hesap']],
  [1,'types','İdari eylem veya işlemin doğrudan kişisel hak ihlalini giderme talebi ____ davasında ileri sürülebilir.','tam yargı','İptalle aynı işlev değildir.',['iptal','seçim','hesap']],
  [2,'types','Yetki, şekil, sebep, konu ve ____ iptal davasında incelenen unsurlardır.','maksat','Kanunun beşli ayrımıdır.',['üye sayısı','nüfus','bütçe']],
  [2,'limits','İdari yargının denetimi hukuka uygunlukla sınırlıdır; ____ denetimi yapılamaz.','yerindelik','İdarenin yerine yönetim tercihi yapılmaz.',['sebep','yetki','şekil']],
  [3,'types','İmtiyaz sözleşmesindeki ____ şartı, 2577 m.2’deki istisna bakımından önemlidir.','tahkim','Uyuşmazlığın çözüm rejimi açısından incelenir.',['bina rengi','kâğıt','dil sayısı']],
  [2,'limits','Mahkeme, idarenin ____ yetkisini kaldıracak biçimde karar veremez.','takdir','Hukuka uygunluk denetimi sürer; idarenin yerini alma yasağı ayrı konudur.',['seçmen','milletvekili','anayasa değiştirme']],
 ],
 flashcard:[
  [1,'types','İptal davası: işlemin hukukiliği','İdari işlemin yetki, şekil, sebep, konu veya maksat bakımından hukuka aykırılığı nedeniyle iptali istenir.','Menfaat ihlali ve diğer kabul şartları ayrıca incelenir.'],
  [1,'types','Tam yargı: kişisel hak ihlali','İdari eylem veya işlemin doğrudan ihlal ettiği kişisel hakkın giderilmesine yönelir.','Zararın giderimi iptal talebiyle aynı değildir.'],
  [1,'types','Beş unsur, tek denetim çerçevesi','Yetki, şekil, sebep, konu ve maksat.','İdari işlemin hukuka uygunluğu bu unsurlarla incelenir.'],
  [1,'limits','Hukukilik ve yerindelik','Mahkeme hukuka uygunluğu denetler; idarenin yerine kendi hizmet tercihini koyamaz.','Takdir alanı hukuk dışı serbestlik değildir.'],
  [1,'types','İdari sözleşme: istisnayı oku','2577 m.2, idari sözleşme uyuşmazlıklarını düzenlerken tahkim öngörülen imtiyazları istisna tutar.','Özel kanunlar ve sözleşmenin niteliği ayrıca değerlendirilir.'],
  [1,'limits','İdarenin yerine işlem kurma yasağı','İdari mahkeme denetim yapar; idari işlem niteliğinde karar vererek takdir yetkisini kaldıramaz.','Hukukilik denetimi idareyi yönetme yetkisi değildir.'],
 ],
 recall:[
  [1,'types','İşlemin ortadan kaldırılması talebinin idari dava türünü söyle.','İptal davası.','Kişisel zarar talebinden ayır.'],
  [1,'types','İdari eylemin doğrudan kişisel hak ihlalini gideren dava türünü hatırla.','Tam yargı davası.','İşlem ve eylemden doğabilir.'],
  [2,'types','İptal davasındaki beş unsuru say.','Yetki, şekil, sebep, konu ve maksat.','İcrailik tasnifi bu beş unsurun yerine geçmez.'],
  [2,'limits','İdari yargıda yapılamayan denetim türünün adını söyle.','Yerindelik denetimi.','Hukuka uygunluk denetimi yapılır.'],
  [3,'types','2577 m.2’nin imtiyaz sözleşmeleri için belirttiği istisnayı hatırla.','Tahkim yolu öngörülen imtiyaz sözleşmesi uyuşmazlıkları.','Bütün kamu sözleşmeleri aynılaştırılmaz.'],
  [2,'limits','İdare yerine karar verme ile hukukilik denetimi neden ayrılır?','Mahkeme idari işlevi üstlenemez; denetim takdir yetkisini kaldıracak işlem kurma yetkisi değildir.','Hukukilik denetimi korunur.'],
 ],
 compass:[
  [2,'types','Başvurucu hukuka aykırı idari işlemin ortadan kaldırılmasını istiyor; henüz zarar tazmini talep etmiyor. İlk dava tasnifi hangisidir?','İptal davası','Talebin konusu işlemin hukukiliği ve ortadan kaldırılmasıdır.',['Tam yargı davası','Ceza davası','Hesap yargılaması','Özel alacak davası']],
  [2,'types','İdari eylemle doğrudan zarar gören kişi zararının giderilmesini istiyor. Uygun idari dava türü hangisidir?','Tam yargı davası','Talep kişisel hak ihlalinin giderilmesidir.',['İptal davası','Anayasa değişikliği denetimi','Seçim itirazı','Hesap yargılaması']],
  [2,'types','İşlem doğru makamca yapılmış; fakat gerekli usul atlanmış. “Yetki doğru, dava gereksiz” notu için hangi düzeltme gerekir?','Diğer işlem unsurları da ayrı ayrı incelenmelidir.','Bir unsurun uygunluğu diğerlerini otomatik olarak uygun yapmaz.',['Doğru makam bütün usul kusurlarını giderir.','Usul yalnız özel sözleşmelerde önemlidir.','İptal davası yalnız işlem adına bakar.','Şekil hiçbir davada denetlenmez.']],
  [3,'limits','Mahkemeden kanuna uygun iki hizmet yönteminden kendi beğendiğini seçip idareye dayatması isteniyor. Hangi sınır gözetilmelidir?','Yerindelik denetimi yasağı','Hukukilik sorunu ile idarenin tercih alanına girme ayrılır.',['Yalnız tebliğ evrakının boyutu','Yalnız davacının mesleği','Yalnız bina kullanımı','Yalnız banka hesabı']],
  [3,'types','İmtiyaz uyuşmazlığında tahkim kaydı yokmuş gibi dava yolu seçiliyor. İlk kontrol hangisidir?','Tahkim şartı ve 2577 m.2’deki istisna araştırılmalıdır.','Uyuşmazlık çözüm yolu sözleşme ve ilgili mevzuatla belirlenir.',['Her sözleşme otomatik ceza davasıdır.','Tahkim her durumda yok sayılır.','Yalnız tarafın nüfusu dikkate alınır.','Bütün uyuşmazlıklar köy seçmenlerine gönderilir.']],
  [3,'limits','Yargıç hukuka aykırılığı saptadıktan sonra idari makamın yerine geçip takdir alanında yeni karar kurmak istiyor. Hangi sınır hatırlatılır?','İdari işlem niteliğinde karar vererek takdir yetkisini kaldıramama','Hukukilik denetimi idari yönetim işlevini devralma değildir.',['Hukukilik denetiminin tamamen yasak olması','Bütün işlemlerin mahkemece yeniden kurulması zorunluluğu','Takdirin her durumda ceza hükmü olması','İdarenin hiçbir kanuna bağlı olmaması']],
 ],
});
judicialReview.title = '2577 sayılı Kanun m.2 ve kullanıcı idare hukuku kaynakları';
judicialReview.url = 'https://mevzuat.adalet.gov.tr/mevzuat/103161';

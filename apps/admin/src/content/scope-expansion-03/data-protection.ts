import {pack,section} from './shared.ts';
const law='https://www.aile.gov.tr/kvkk/mevzuat/';
const consent='https://www.kvkk.gov.tr/Icerik/2037/Acik-Riza-Alirken-Dikkat-Edilecek-Hususlar';
export const dataProtectionSpec=pack('data-protection','Demokratikleşme ve İnsan Hakları','Kişisel veriler, açık rıza ve başvuru yolları','6698 · genel ilkeler ve ilgili kişi hakları',law,{
 a:section('6698 m.3–5; KVKK açık rıza açıklaması','Rıza ile genel ilkeleri birlikte değerlendirir.','Açık rıza belirli konuya ilişkin, bilgilendirmeye dayalı ve özgür iradeyle açıklanır. Genel ve sınırsız battaniye rıza bu şartları karşılamaz. Kanundaki diğer işleme şartları da ayrıca değerlendirilir; her işleme sadece rızaya bağlı değildir. Rıza genel ilkelere uyma yükümlülüğünü kaldırmaz.',consent),
 b:section('6698 m.4, 10, 11','Amaçla sınırlılık, aydınlatma ve hakları ayırır.','İşleme hukuka ve dürüstlüğe uygun; doğru ve gerektiğinde güncel; belirli, açık ve meşru amaçlı; amaçla bağlantılı, sınırlı ve ölçülü olmalıdır. Veriler mevzuatta öngörülen veya amaç için gereken süre tutulur. Aydınlatma, veri sorumlusu ve amaç gibi bilgileri sağlar. İlgili kişi işlenip işlenmediğini öğrenme, bilgi isteme ve yanlış verinin düzeltilmesini isteme haklarına sahiptir.',law),
 c:section('6698 m.13–14; KVKK 2026 bülteni ile karşılaştırma','Önce başvuru, sonra şikâyet ve çift üst süreyi ayırır.','Önce veri sorumlusuna başvurulur; talepler en kısa sürede ve en geç 30 gün içinde kural olarak ücretsiz sonuçlandırılır, ayrıca maliyet varsa Kurul tarifesi uygulanabilir. Ret, yetersiz cevap veya süresinde cevap verilmemesi halinde Kurula şikâyet: cevabın öğrenilmesinden 30 gün, her halde başvurudan 60 gün. Veri sorumlusuna başvuru tüketilmeden şikâyet yolu kullanılamaz. Genel hükümlere göre tazminat hakkı saklıdır.',law),
},{quiz:[
 [1,'a','Açık rızanın unsurları arasında hangisi bulunur?','Bilgilendirmeye dayanma','Belirli konu ve özgür irade de gerekir.',['Her konu için sınırsız yetki verme','İlgili kişiden gizli tutulma','Sessizliği her durumda onay sayma','Her durumda noter onayı taşıma']],
 [1,'b','İşlenen yanlış kişisel veri için ilgili kişinin hangi talebi m.11 kapsamında yer alır?','Verinin düzeltilmesini isteme','Yanlış veya eksik işlenmenin düzeltilmesi bir haktır.',['Her kurumun bütün verilerini yayımlatma','Her veriyi sınırsız süre saklatma','Başka kişilerin verilerini edinme','Her işleme amacını kaldırma']],
 [1,'c','Veri sorumlusunun başvuruyu sonuçlandırma üst süresi hangisidir?','30 gün','En kısa sürede ve en geç 30 gün.',['7 gün','15 iş günü','30 iş günü','60 iş günü']],
 [2,'a','“Her türlü verimin gelecekte belirlenecek bütün amaçlarla işlenmesine razıyım.” beyanı hangi açıdan sorunludur?','Belirli konu ve bilgilendirilmiş irade koşullarını karşılamaması','Battaniye rıza sınırsız izin değildir.',['Rızanın mutlaka sözlü olması gerekmesi','Rızanın yalnız kamu görevlisine verilebilmesi','Rızanın sadece mahkeme huzurunda açıklanabilmesi','Rızada tarih bulunmasının yasak olması']],
 [2,'b','Bir hizmet için gerekenden fazla kişisel veri toplanması en doğrudan hangi ilkeyle çelişir?','Amaçla bağlantılı, sınırlı ve ölçülü olma','İhtiyaç fazlası veri ölçülülük testine girer.',['İlgili kişinin bilgi isteme hakkının varlığı','Başvurunun elektronik cevaplanabilmesi','Veri sorumlusunun kimliğinin açıklanması','Yanlış verinin düzeltilmesi hakkı']],
 [2,'c','Kurula şikâyetten önce hangi başvuru yolu tüketilmelidir?','Veri sorumlusuna başvuru','m.13–14 ilişkisidir.',['Her durumda noter ihtarı','Her durumda ceza davası','Her durumda TBMM dilekçesi','Her durumda BEDK itirazı']],
 [2,'b','Kişisel verilerin süresiz saklanacağına ilişkin genel bir tercih hangi ilkeye aykırı olabilir?','Yasal veya işleme amacı için gerekli süre kadar muhafaza','Saklama süresi amaç ve hukukla sınırlıdır.',['Veri sorumlusunun kimliğini açıklama','Yanlış bilgiyi düzeltme','İşlem hakkında bilgi isteme','İlgili kişiye cevap verme']],
 [3,'c','Veri sorumlusuna başvurudan 45 gün sonra ret cevabı öğrenilmiştir. Kanuni şikâyet üst sınırları birlikte değerlendirildiğinde en geç hangi başvuru gününe kadar şikâyet edilebilir?','60. gün','Cevaptan 30 gün hesabı 75’e gider; her halde başvurudan 60 gün sınırı daha erkendir.',['30. gün','45. gün','75. gün','90. gün']],
 [3,'a','I. Rıza genel ilkeleri ortadan kaldırmaz. II. Kanundaki diğer işleme şartları da değerlendirilir. III. Her kişisel veri işleme yalnız rıza ile mümkündür. Hangileri doğrudur?','I ve II','Rıza tek olası hukuki dayanak değildir.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 [3,'c','Veri sorumlusuna başvurudan 10 gün sonra ret öğrenilmiştir. İki kanuni şikâyet süresi birlikte uygulandığında üst sınır hangi gündür?','40. gün','Cevaptan 30 gün=40; başvurudan 60 günlük sınırdan erkendir.',['30. gün','60. gün','70. gün','90. gün']],
 ],trueFalse:[
 [1,'a','Açık rıza özgür iradeyle açıklanmalıdır.','true','Baskı veya belirsiz sınırsız izin yeterli değildir.'],
 [2,'b','Geçerli rıza varsa amaçla sınırlılık ilkesi uygulanmaz.','false','Genel ilkeler ayrıca geçerlidir.'],
 [3,'c','Kurula şikâyette cevabın öğrenilmesinden 30 gün yanında başvurudan 60 günlük üst sınır da dikkate alınır.','true','İki sınır birlikte uygulanır.'],
 ],fillBlank:[
 [1,'c','Veri sorumlusuna başvuru en geç ___ gün içinde sonuçlandırılır.','30','Kural olarak ücretsizdir.',['7','15','60']],
 [2,'a','Açık rıza belirli konuya ilişkin, bilgilendirmeye dayalı ve ___ iradeyle açıklanır.','özgür','İradenin serbest olması gerekir.',['zorlanmış','varsayılmış','belirsiz']],
 [3,'c','Kurula şikâyette her halde ilk başvurudan ___ günlük üst sınır vardır.','60','Cevaptan 30 gün sınırı da uygulanır.',['15','30','90']],
 ],flashcard:[
 [1,'a','Kart: Açık rıza','Belirli konu + bilgilendirme + özgür irade.','Sınırsız genel rıza değildir.'],
 [2,'b','Kart: Veri minimizasyonu','Amaçla bağlantılı, sınırlı ve ölçülü veri işleme.','Rıza bu ilkeyi kaldırmaz.'],
 [3,'c','Kart: Başvuru sırası','Önce veri sorumlusu; sonra koşulları varsa Kurul. Cevap 30 gün; şikâyet cevaptan 30, her halde başvurudan 60 gün.','Tazminat hakkı ayrıca saklıdır.'],
 ],recall:[
 [1,'b','Yanlış veri için hangi hakkı hatırlarsın?','Düzeltilmesini isteme hakkı.','6698 m.11.'],
 [2,'a','Rıza verildi diye bütün genel ilkelerden vazgeçilebilir mi?','Hayır; amaçla sınırlılık ve diğer genel ilkeler ayrıca geçerlidir.','Dayanak ile ilke farklıdır.'],
 [3,'c','Başvurunun 20. gününde ret öğrenilmişse şikâyet üst sınırı hangi gündür?','50. gün: 20+30; başvurudan 60 gün sınırından önce.','İki sınırdan erken olanı seç.'],
 ],compass:[
 [1,'b','Kayıttaki adres yanlış. İlgili kişi olarak hangi yolu seçersin?','Veri sorumlusundan düzeltme istemek','İlgili kişi hakkıdır.',['Başka kişilerin kayıtlarını istemek','Kaydın doğruluğunu incelemeden çoğaltmak','Yanlış kaydı süresiz saklatmak','Kuruma yeni amaçlar için sınırsız izin vermek']],
 [2,'a','Rıza kutusu bütün gelecekteki amaçları kapsıyor. Ne kontrol edersin?','Konu belirginliği, bilgilendirme ve irade özgürlüğünü','Battaniye rıza yeterli değildir.',['Yalnız kutunun seçili görünmesini','Yalnız formun uzunluğunu','Yalnız sözleşmede rıza kelimesini','Yalnız veri sorumlusunun ticari adını']],
 [3,'c','Başvurunun 35. gününde ret öğrenildi. Şikâyet hesabında hangi üst sınırı seçersin?','Başvurunun 60. gününü','35+30=65; her halde 60 günlük sınır önce gelir.',['Başvurunun 65. gününü','Başvurunun 75. gününü','Başvurunun 90. gününü','Cevaptan itibaren 60. günü']],
 ]});

import { expansion } from './shared.ts';

export const acts = expansion('acts', 'İdare Hukuku', 'İdari işlemin özellikleri ve türleri', 'admin', [
 ['features','PDF s.25; Çıtlak PDF s.18','Tek yanlılık, icrailik ve maddi uygulama birbirinden ayrılır.'],
 ['types','PDF s.26–28; Çıtlak PDF s.17–18','Düzenleyici/birel, şart/öznel ve irade oluşumuna göre işlem türleri.'],
], {
 quiz: [
  [1,'features','İdarenin, muhatabının kabulünü aramaksızın hukuki sonuç doğuran karar alabilmesi aşağıdaki özelliklerden hangisiyle açıklanır?','Tek yanlılık','Muhatabın rızası işlemin kurulmasının zorunlu unsuru değildir; bu özellik tek yanlılıktır.',['Süreklilik','Uyarlanabilirlik','Kolektiflik','Öngörülemezlik']],
  [2,'features','Bir taşınmazın boşaltılmasına ilişkin kararın alınması ile kararın fiilen uygulanması karşılaştırıldığında aşağıdaki eşleştirmelerden hangisi doğrudur?','Hukuki etki: icrailik; maddi uygulama: resen icra','İcrailik hukuk düzenindeki etkiyi, resen icra kararın maddi dünyada uygulanmasını ifade eder.',['Hukuki etki: resen icra; maddi uygulama: icrailik','Hukuki etki: kolektiflik; maddi uygulama: şart işlem','Hukuki etki: vesayet; maddi uygulama: hiyerarşi','Hukuki etki: emprevizyon; maddi uygulama: iltizam']],
  [2,'types','Öğrencilerin tümüne uygulanmak üzere devam koşullarını soyut biçimde belirleyen ve bir öğrenciye uygulanmasıyla tükenmeyen işlem aşağıdakilerden hangisidir?','Düzenleyici işlem','Belirli kişiye yönelik karar değil, tekrar uygulanabilen genel kural konulmuştur.',['Birel işlem','Kolektif işlem','Öznel işlem','Hazırlık işlemi']],
  [1,'types','Bir kişinin kamu görevlisi statüsüne alınması, maddi açıdan aşağıdaki işlem türlerinden hangisine örnektir?','Şart işlem','Atama, kişiyi önceden kuralları belirlenmiş nesnel bir statüye sokar.',['Öznel işlem','Düzenleyici işlem','İstişari işlem','Sözleşme']],
  [2,'types','Bir kurulun üyelerinin aynı toplantıda oy kullanmasıyla alınan karar, iradenin oluşumuna göre hangi türdedir?','Kolektif işlem','Birden çok irade kurul bünyesinde birlikte açıklanır. Ayrı makamların sıralı katılımı karma işlemdir.',['Karma işlem','Basit işlem','Zımni işlem','Düzenleyici işlem']],
  [3,'types','I. Bir kişinin burs başvurusunun kabulü\nII. Bir kişinin ruhsat başvurusunun kabulü\nIII. Bir kişiye idari para cezası verilmesi\nBu işlemlerden hangileri, muhatabı üzerindeki etkisine göre yararlandırıcı niteliktedir?','I ve II','Burs ve ruhsat kişiye yarar sağlar; para cezası yükümlendirici niteliktedir. Bu tasnif, irade sayısı tasnifinden farklıdır.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 ],
 trueFalse: [
  [1,'features','Tek yanlı bir idari kararın kurulması, her durumda muhatabının kabulüne bağlıdır.','false','Tek yanlılık, muhatabın kabulünün zorunlu olmamasını ifade eder.'],
  [2,'features','İcrailik ile resen icra aynı şeyi ifade etmez.','true','İlki hukuki etki, ikincisi maddi uygulamadır.'],
  [1,'types','Genel ve soyut bir yönetmelik hükmü tek kişiye uygulanınca kendiliğinden tükenir.','false','Düzenleyici hüküm yürürlükte kaldıkça kapsamına giren durumlara uygulanabilir.'],
  [2,'types','Kurul üyelerinin birlikte karar vermesi, kolektif işlem örneğidir.','true','Kolektif işlemde iradeler kurul içinde birlikte açıklanır.'],
  [2,'types','Kişiyi önceden belirlenmiş bir statüye sokan işlem, şart işlem olarak nitelendirilebilir.','true','Statünün genel kuralları kişiye uygulanır.'],
  [2,'types','Bir idari para cezası, muhatabının hukuki alanını genişlettiği için yararlandırıcıdır.','false','Para cezası yükümlendirici işlemdir.'],
 ],
 fillBlank: [
  [1,'features','İlgilinin rızası aranmaksızın karar alınması, işlemin ____ özelliğiyle ilgilidir.','tek yanlılık','Karşı tarafın onayını aramama tek yanlılıktır.',['kolektiflik','uyarlanabilirlik','tarafsızlık']],
  [2,'features','Kararın hukuk düzeninde sonuç doğurması ____ olarak adlandırılır.','icrailik','Maddi uygulama ile hukuki etki karıştırılmamalıdır.',['resen icra','iltizam','vesayet']],
  [1,'types','Genel, soyut ve uygulanmakla tükenmeyen kurallar içeren idari işlem ____ işlemdir.','düzenleyici','Somut kişiye yönelik karar bireldir.',['birel','öznel','basit']],
  [2,'types','Bir öğrencinin mevcut öğrencilik statüsüne alınması, maddi açıdan ____ işlemdir.','şart','İşlem, kuralları önceden belirlenmiş statüye giriş sağlar.',['öznel','kolektif','zımni']],
  [2,'types','Birden fazla makamın iradesinin belirli sırayla tamamlanmasıyla oluşan işlem ____ işlemdir.','karma','Sıralı makam katılımı ile kurulun birlikte iradesi ayrılır.',['kolektif','basit','istişari']],
  [1,'types','Kişinin malvarlığına borç yükleyen idari karar, etkisine göre ____ niteliktedir.','yükümlendirici','Borç ve ödev yükleme, yarar sağlamadan farklıdır.',['yararlandırıcı','hazırlayıcı','belirleyici']],
 ],
 flashcard: [
  [1,'features','Tek yanlılık: karar için rıza gerekir mi?','İdare tek yanlı kararı kendi iradesiyle kurar; muhatabın kabulü zorunlu değildir.','İşlem türüne ilişkin özellik, idarenin sözleşmelerine otomatik olarak taşınmaz.'],
  [1,'features','İcrailik ve resen icra: iki ayrı aşama','İcrailik hukuki sonuç doğurmadır. Resen icra, kararın idarece maddi dünyada uygulanmasıdır.','Resen icra için gerekli yetki ve usuller ayrıca aranır.'],
  [1,'types','Düzenleyici mi, birel mi?','Genel ve soyut kural düzenleyicidir. Belirli kişi veya somut durum hakkında karar bireldir.','İşlemin adı tek başına sınıflandırmaya yetmez; içeriğine bakılır.'],
  [1,'types','Şart işlem neyi değiştirir?','Kişiyi veya nesneyi kuralları önceden belirlenmiş hukuki statüye sokar ya da o statüden çıkarır.','Atama ve öğrenciliğe kabul statü örnekleridir.'],
  [1,'types','Kolektif ve karma işlem ayrımı','Kolektifte kurul üyeleri birlikte irade açıklar; karmada ayrı makamların iradeleri belirli sırayla birleşir.','İrade sayısı tek başına karma işlem demek değildir.'],
  [1,'types','Yararlandırıcı ve yükümlendirici işlem','Burs verilmesi yararlandırıcı; para cezası ve vergi yükümlülüğü yükümlendiricidir.','Bu tasnif işlemin muhataba etkisine göre yapılır.'],
 ],
 recall: [
  [1,'features','Muhatabın onayını aramama özelliğini hatırla.','Tek yanlılık.','Onay ile tebliğ birbirinden farklıdır.'],
  [2,'features','Hukuki sonuç ve maddi uygulama için kullanılan iki kavramı söyle.','İcrailik ve resen icra.','Karar ile sahadaki uygulama aynı aşama değildir.'],
  [1,'types','Kuralın tek uygulamayla tükenmemesi hangi tasnifi düşündürür?','Düzenleyici işlem.','Genellik ve soyutlukla birlikte değerlendirilir.'],
  [2,'types','Nesnel bir statüye giriş sağlayan işlemin adını hatırla.','Şart işlem.','Statünün kuralları atanan kişi için yeniden yazılmaz.'],
  [2,'types','Bir kurul kararı ile sıralı makam onayları hangi iki kavrama karşılık gelir?','Kolektif işlem ve karma işlem.','Kurul içinde birlikte oluşma ile sıralı tamamlanmayı ayır.'],
  [1,'types','Burs verilmesi ve para cezası verilmesini muhataba etkisi bakımından karşılaştır.','Burs yararlandırıcı, para cezası yükümlendiricidir.','Her ikisi de somut kişiye yönelik birel karar olabilir.'],
 ],
 compass: [
  [1,'features','Bir aday, “Atanmamı kabul etmedim; bu yüzden atama kararı hiç kurulamaz.” diyor. Yalnız işlemin kurulması bakımından doğru değerlendirme hangisidir?','Atama kararının kurulması adayın kabulüne bağlı değildir.','İşlemin kurulması ile göreve başlamaya ilişkin yükümlülükler ayrıdır.',['Atama ancak karşılıklı sözleşmeyle kurulabilir.','Kabul yoksa karar mutlaka düzenleyicidir.','Kabul yoksa karar mutlaka kolektiftir.','Rıza yoksa işlem yargı kararıyla kurulur.']],
  [2,'features','İdare bir yükümlülük getirmiş, henüz sahada uygulamamıştır. İnceleme notuna hangi ayrım yazılmalıdır?','Hukuki sonuç doğması, fiilen uygulanmış olmayı gerektirmez.','İcrailik, resen icranın mutlaka gerçekleşmiş olduğu anlamına gelmez.',['Uygulanmayan karar hiçbir hukuki sonuç doğuramaz.','Her icrai karar düzenleyicidir.','İcrailik yalnız para cezaları için geçerlidir.','Resen icra tek yanlılığın yerine geçen bir türdür.']],
  [2,'types','Bir kurum aynı metinde tüm başvurular için ölçüt koyuyor; ayrı kararla Zeynep’in başvurusunu reddediyor. Bu iki işlemin tasnifi hangisidir?','Ölçütler düzenleyici; Zeynep hakkındaki karar bireldir.','Genel kural ile somut uygulama ayrılmıştır.',['İkisi de düzenleyicidir.','İkisi de şart işlemdir.','Ölçütler birel; ret kararı düzenleyicidir.','Ölçütler karma; ret kararı kolektiftir.']],
  [2,'types','Bir kurulun beş üyesi oy kullanarak karar almıştır. Editör bunu “beş irade olduğundan karma işlem” diye etiketlemiştir. Doğru düzeltme hangisidir?','Kurul içinde birlikte irade oluştuğu için kolektif işlem denmelidir.','Karma tasnifi için ayrı makamların sıralı iradeleri gerekir.',['Üye sayısı üçü geçince düzenleyici işlem olur.','Her kurul kararı basit işlemdir.','Oy çokluğu varsa mutlaka zımni işlem olur.','Beş irade her durumda karma işlem oluşturur.']],
  [3,'types','Bir kişiye kamu görevlisi statüsü kazandıran karar için yalnız tek etiket kullanılacak deniyor. En doğru yaklaşım hangisidir?','Farklı tasnif ölçütlerine göre hem birel hem şart işlem olabilir.','Somut muhatap ile statüye giriş farklı ölçütlerdir; etiketler birbirini dışlamaz.',['Şart işlemse hiçbir zaman birel olamaz.','Birel işlemse hiçbir zaman yararlandıramaz.','Statü kazandıran her karar düzenleyicidir.','Atamalar her durumda kolektif işlem olmak zorundadır.']],
  [2,'types','Bir kişiye burs verilmesi ve başka bir kişiye ceza verilmesi aynı listede yararlandırıcı diye işaretlenmiş. Hangi düzeltme uygundur?','Ceza yükümlendirici, burs yararlandırıcı olarak ayrılmalıdır.','Muhatabın hukuki alanına etkisi esas alınır.',['Her ikisi de yükümlendirici yapılmalıdır.','Her ikisi de yalnız karma olarak yazılmalıdır.','Burs yükümlendirici, ceza yararlandırıcıdır.','Kişi sayısı bilinmeden etkisi değerlendirilemez.']],
 ],
});

export const elements = expansion('elements', 'İdare Hukuku', 'İşlemin unsurları, yetki ve sona erme', 'admin', [
 ['elements','PDF s.29–35; Çıtlak PDF s.16–17','Yetki, şekil, sebep, konu ve maksat; bağlı yetki ve takdir yetkisi.'],
 ['ending','PDF s.36–37; Çıtlak PDF s.19','Geri alma ile kaldırmanın zaman bakımından etkisi.'],
], {
 quiz: [
  [1,'elements','İdari işlemi hangi makamın yapabileceği aşağıdaki unsurlardan hangisi kapsamında incelenir?','Yetki','İşlemi yapan kişi veya makam yetki unsuruna ilişkindir.',['Şekil','Sebep','Konu','Maksat']],
  [2,'elements','Bir izin, gerekli fiili koşulun gerçekleştiği sanılarak verilmiştir; oysa bu koşul hiç gerçekleşmemiştir. İşlem öncelikle hangi unsur yönünden sakattır?','Sebep','Kararı doğuran maddi olgunun bulunmaması sebep sakatlığıdır.',['Yetki','Şekil','Konu','Maksat']],
  [2,'elements','Fiil sabit olduğu hâlde kanunun bu fiil için öngörmediği bir yaptırım uygulanmıştır. Sakatlık öncelikle hangi unsurdadır?','Konu','Sebep mevcut fakat yaratılan hukuki sonuç kanuna aykırıdır.',['Yetki','Şekil','Sebep','Maksat']],
  [2,'elements','Kanunen savunma alınması gereken bir disiplin sürecinde bu aşama atlanmıştır. Bu eksiklik hangi unsurla ilgilidir?','Şekil','Savunma, işlemin kurulmasında uyulması gereken usul güvencesidir.',['Yetki','Sebep','Konu','Maksat']],
  [2,'elements','Bir makam yetkisini, kamu yararı yerine kişisel husumetini gerçekleştirmek amacıyla kullanmıştır. Aşağıdakilerden hangisi söz konusudur?','Maksat yönünden sakatlık','Kişisel amaç için yetki kullanımı amaç saptırmasıdır.',['Şekil yönünden sakatlık','Sebep yönünden sakatlık','Konu yönünden sakatlık','Zaman yönünden yetkisizlik']],
  [2,'ending','İdarenin hukuka aykırı kararını, tesis edildiği tarihten itibaren sonuçlarını ortadan kaldıracak biçimde sona erdirmesi aşağıdakilerden hangisidir?','Geri alma','Geri alma geçmişe; kaldırma geleceğe etkili sona erdirmedir.',['Kaldırma','Değiştirme','Onaylama','Tebliğ']],
 ],
 trueFalse: [
  [1,'elements','İşlemi yapmaya yetkili makamın belirlenmesi, konu unsurunun incelenmesidir.','false','Makamın işlem yapma yetkisi yetki unsurundadır.'],
  [2,'elements','İşlemi gerektiren olgunun mevcut olup olmadığı sebep unsuruyla ilgilidir.','true','Sebep, işlemi doğuran maddi ve hukuki dayanakları içerir.'],
  [2,'elements','Sebebin varlığı ile o sebebe bağlanan hukuki sonuç aynı unsur değildir.','true','Sebep ile konu ayrı incelenir.'],
  [2,'elements','Takdir yetkisi, idareyi kamu yararı ve hukuk kurallarından bağımsız kılar.','false','Takdir yetkisi hukuk içinde kullanılmalıdır.'],
  [1,'ending','Kaldırma, kararın gelecekteki etkilerini sona erdirir.','true','Geriye etkili sona erdirme geri almadır.'],
  [2,'ending','Geri alma ile kaldırma zaman bakımından aynı sonucu doğurur.','false','Geri alma geçmişe, kaldırma geleceğe etkilidir.'],
 ],
 fillBlank: [
  [1,'elements','İdari kararı doğuran maddi olgu ve hukuki dayanaklar ____ unsurunda incelenir.','sebep','Kararın sonucu konu, dayanağı sebeptir.',['konu','şekil','maksat']],
  [1,'elements','İşlemin meydana getirdiği hukuki sonuç ____ unsurudur.','konu','Örneğin uygulanan yaptırımın türü konu kapsamındadır.',['sebep','yetki','şekil']],
  [1,'elements','Kamu yararı dışında kişisel çıkarla karar alınması ____ sakatlığı oluşturur.','maksat','Amaç saptırması söz konusudur.',['yetki','şekil','konu']],
  [2,'elements','Kanuni şartlar oluşunca tek bir karar verilmesi gereken durumda ____ yetki söz konusudur.','bağlı','İdare sonuç seçimi bakımından serbest değildir.',['takdir','vesayet','kurucu']],
  [1,'ending','Geçmişe etkili olarak sona erdirme ____, geleceğe etkili sona erdirme kaldırmadır.','geri alma','Zaman etkisi temel ayrımdır.',['onay','tebliğ','yetki devri']],
  [1,'ending','İşlemin yalnız ileriye yönelik sona erdirilmesi ____ olarak adlandırılır.','kaldırma','Önceki etkilerin kaldırılmasıyla özdeş değildir.',['geri alma','resen icra','kolektiflik']],
 ],
 flashcard: [
  [1,'elements','Beş unsur: kim, nasıl, neden, ne, hangi amaçla?','Yetki: kim? Şekil: nasıl? Sebep: neden? Konu: hangi hukuki sonuç? Maksat: hangi amaç?','Bu sorular unsur ayrımını hatırlatır; somut olay ayrıca incelenir.'],
  [1,'elements','Sebep mi, konu mu?','Gerekli fiil gerçekleşmemişse sebep; fiil gerçekleştiği hâlde yanlış yaptırım uygulanmışsa konu sorgulanır.','Olgu ile sonucun birbirinden ayrılması gerekir.'],
  [1,'elements','Savunma ve usul güvencesi','Kanunun aradığı savunma aşamasının atlanması, şekil ve usul yönünden hukuka aykırılık doğurabilir.','Fiilin varlığı, usul güvencesini gereksiz kılmaz.'],
  [1,'elements','Takdir yetkisi keyfilik değildir','İdareye seçenek tanınması hukuk sınırlarını ortadan kaldırmaz; yetki kamu yararı için kullanılır.','Yerindelik denetimi ile hukuka uygunluk denetimi ayrıdır.'],
  [1,'ending','Geri alma: geriye dönük etki','Hukuka aykırı işlemin geçmişe etkili biçimde idarece sona erdirilmesidir.','Süre, kazanılmış hak ve istisnalar ayrıca incelenir; her işlem için sınırsız geri alma varsayılmaz.'],
  [1,'ending','Kaldırma: ileriye dönük etki','İşlemin gelecekteki sonuçlarını sona erdirir; geçmiş etkilerini kendiliğinden silmez.','Geri almayla zaman bakımından farklıdır.'],
 ],
 recall: [
  [1,'elements','İdari işlemin beş unsurunu say.','Yetki, şekil, sebep, konu ve maksat.','İrade sayısı bu beş unsurdan biri değildir.'],
  [2,'elements','Olgu yokluğu ve yanlış hukuki sonuç için hangi iki unsur incelenir?','Sebep ve konu.','Olgu sebeptir; yaratılan sonuç konudur.'],
  [1,'elements','Kararın kişisel intikam için alınması hangi unsuru ilgilendirir?','Maksat.','Kamu yararı yerine başka amaç güdülmüştür.'],
  [2,'elements','Bağlı yetki ile takdir yetkisinin sonuç seçimi açısından ayrımını hatırla.','Bağlı yetkide şartlar sonucu belirler; takdirde hukuk içinde seçim alanı vardır.','Her iki durumda da hukuka uygunluk aranır.'],
  [1,'ending','İdarenin geçmişe ve geleceğe etkili sona erdirme yöntemlerinin adlarını söyle.','Geri alma ve kaldırma.','İptal ise yargısal karar olabilir.'],
  [2,'ending','Kaldırmanın geçmiş etkiler üzerindeki sonucunu hatırla.','Kaldırma, geçmiş etkileri sırf kaldırma kararıyla ortadan kaldırmaz.','Geleceğe etki esastır.'],
 ],
 compass: [
  [2,'elements','Dosyada doğru makam, kanuni usul ve kamu yararı vardır; ancak dayanak gösterilen olay gerçekte yaşanmamıştır. Hangi unsur özellikle incelenmelidir?','Sebep','İşleme dayanak olgunun gerçekliği sorgulanır.',['Yetki','Şekil','Konu','Maksat']],
  [2,'elements','Kanun fiil için uyarma öngörüyor. Fiil sabit; yetkili makam aynı fiile başka tür yaptırım uyguluyor. Bu sınırlı varsayımda doğru tespit hangisidir?','Konu, kanuni sonuca aykırıdır.','Fiil varsayım gereği sabittir; sorun seçilen hukuki sonuçtadır.',['Sebep yoktur.','Yetki gaspı vardır.','Kolektiflik eksiktir.','Maksat kesinlikle kişisel çıkardır.']],
  [1,'elements','Kararı hazırlayan kişi, “Fiil sabit olduğundan savunmaya gerek yok.” diyor. Doğru cevap hangisidir?','Kanunun aradığı savunma usulü fiil sabit olsa da uygulanmalıdır.','Maddi dayanak ile usul güvencesi ayrı konulardır.',['Fiilin sabitliği tüm usul eksiklerini giderir.','Savunma yalnız düzenleyici işlemlerde gerekir.','Savunma alınması yetki devri anlamına gelir.','Savunma kamu yararına engel olduğu için alınmaz.']],
  [3,'elements','Bir makam kanuni seçim alanını kişisel düşmanlık amacıyla kullanıyor. “Takdir yetkisi var, denetlenemez.” görüşünü nasıl değerlendirirsin?','Takdir yetkisi, amaç yönünden hukuka uygunluk denetimini dışlamaz.','Takdir keyfilik değildir; kamu yararı dışındaki amaç hukuki sorundur.',['Takdir her türlü amacı hukuka uygun kılar.','Takdir ancak yasama organına tanınabilir.','Takdir yetkisinde karar mutlaka zımnidir.','Her seçim alanı yetki gaspı oluşturur.']],
  [2,'ending','İdare kararın yalnız bundan sonraki sonuçlarını sonlandırmak istiyor. Zaman etkisini hangi yöntem doğru karşılar?','Kaldırma','Geçmiş etkilerin de silinmesi hedeflenmiyor.',['Geri alma','Yargısal iptal','Yetki devri','Onay']],
  [2,'ending','İnceleme notunda “geri alma, tebliğden sonrası için etkilidir” yazıyor. Düzeltme hangisidir?','Geri alma geçmişe; kaldırma geleceğe etkilidir.','Tebliğ anı kavramsal zaman ayrımının yerine geçmez.',['İki yöntem de yalnız geleceğe etkilidir.','Geri alma yalnız mahkemece yapılır.','Kaldırma daima işlemin ilk tarihinden etkilidir.','Her geri alma bir sözleşmedir.']],
 ],
});

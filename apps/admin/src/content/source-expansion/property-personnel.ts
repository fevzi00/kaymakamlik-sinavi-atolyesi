import { expansion } from './shared.ts';

export const property = expansion('property', 'İdare Hukuku', 'Kamu malları ve kamulaştırma', 'admin', [
 ['classification','PDF s.52','Sahipsiz, orta ve hizmet malları; idarenin özel malları. Tüm kamu mallarına ilişkin istisnasız genellemeler kullanılmadı.'],
 ['expropriation','PDF s.53–54; Anayasa m.46','Özel mülkiyetteki taşınmaz, kamu yararı, kısmi kamulaştırma ve peşin ödeme kuralı.'],
], {
 quiz: [
  [1,'classification','Kamu hizmetine tahsis edilmiş bir adliye binası, klasik kamu malı tasnifinde hangi gruptadır?','Hizmet malı','Bina doğrudan kamu hizmetinin yürütülmesinde kullanılmaktadır.',['Orta malı','Sahipsiz mal','İdarenin özel malı','Özel kişinin malı']],
  [1,'classification','Halkın ortak kullanımına ayrılmış bir meydan hangi kamu malı türüne örnektir?','Orta malı','Ortak yararlanma için tahsis esastır.',['Hizmet malı','İdarenin özel malı','Sahipsiz mal','Ticari stok']],
  [2,'classification','Mülkiyeti idarede olan bir taşınmaz, herhangi bir kamu hizmetine veya ortak kullanıma tahsis edilmemiş ve özel mülkiyet rejimine elverişlidir. Hangi tasnif uygundur?','İdarenin özel malı','İdareye ait olmak tek başına dar anlamda kamu malı rejimini göstermez.',['Her durumda hizmet malı','Her durumda orta malı','Sahipsiz mal','Her durumda kıyı']],
  [2,'expropriation','Anayasa’nın 46. maddesindeki kamulaştırma yetkisinin doğrudan konusu aşağıdakilerden hangisidir?','Özel mülkiyetteki taşınmaz','Kamulaştırma, özel taşınmaz üzerinde kamu yararı için uygulanır; bütün mal edinme usulleriyle aynı değildir.',['Her türlü özel taşınır','Kamu kurumunun bütün evrakı','Kişinin çalışma emeği','Kişinin vatandaşlık statüsü']],
  [2,'expropriation','Bir taşınmazın yalnız yol güzergâhına rastlayan kısmının edinilmesi, Anayasa’daki kamulaştırma yetkisi açısından nasıl değerlendirilir?','Taşınmazın bir kısmı da kamulaştırılabilir.','Anayasa tümünü veya bir kısmını kapsar; diğer kanuni şartlar ayrıca uygulanır.',['Taşınmaz mutlaka bütünüyle alınmalıdır.','Kısmi edinme ancak taşınırlar için mümkündür.','Kısmi edinmede kamu yararı aranmaz.','Kısmi edinme hiçbir bedel gerektirmez.']],
  [3,'expropriation','Kamulaştırmada bedelin ödenmesiyle ilgili genel anayasal kural aşağıdakilerden hangisidir?','Gerçek karşılığın peşin ödenmesi; Anayasa’daki belirli hâllerde kanuni taksit imkânı','Peşin ödeme kuraldır; taksitlendirme sınırsız ve genel değildir.',['Her kamulaştırmada sınırsız taksit','Bedelin tamamen isteğe bağlı olması','Yalnız sembolik karşılık ödenmesi','Malikin vatandaşlığına göre bedelsiz edinme']],
 ],
 trueFalse: [
  [1,'classification','Kamu hizmetinde kullanılan bir hastane binası hizmet malına örnek olabilir.','true','Hizmete tahsis edilmiş bina esas alınmıştır.'],
  [1,'classification','İdarenin mülkiyetinde olan bütün mallar mutlaka ortak kullanıma ayrılmış orta malıdır.','false','Hizmet ve özel mal gibi başka gruplar vardır.'],
  [2,'classification','İdarenin özel malları ile kamu hizmetine tahsisli malların rejimi aynı kabul edilmemelidir.','true','Mülkiyet ile tahsis ve hukuki rejim ayrıdır.'],
  [2,'expropriation','Anayasa m.46, özel taşınmazın yalnız bir kısmının kamulaştırılmasına da izin verir.','true','Tam veya kısmi kamulaştırma öngörülür.'],
  [2,'expropriation','Kamulaştırma yetkisinin kamu yararı amacıyla kullanılması gerekir.','true','Salt kişisel menfaat amacı yeterli değildir.'],
  [2,'expropriation','Taksitlendirme her kamulaştırmada herhangi bir şart aranmadan uygulanabilir.','false','Anayasal istisnalar ve kanuni koşullar vardır.'],
 ],
 fillBlank: [
  [1,'classification','Kamu hizmetine tahsisli bir okul binası ____ malı grubundadır.','hizmet','Hizmetin görülmesi için kullanılmaktadır.',['orta','sahipsiz','özel kişi']],
  [1,'classification','Ortak yararlanmaya ayrılmış yol ve meydanlar ____ mallarıdır.','orta','Halkın ortak kullanımı esas alınır.',['hizmet','idarenin özel','sahipsiz']],
  [2,'classification','Kamu hizmetine tahsis edilmeyen, özel mülkiyete elverişli idare malı ____ mal olarak incelenebilir.','özel','İdareye ait her mal aynı rejimde değildir.',['orta','sahipsiz','hizmet']],
  [1,'expropriation','Kamulaştırmanın anayasal konusu özel mülkiyetteki ____ mallardır.','taşınmaz','Taşınır edinmenin farklı usulleri vardır.',['taşınır','kişisel emek','vatandaşlık']],
  [1,'expropriation','Kamulaştırma yetkisi ____ amacıyla kullanılmalıdır.','kamu yararı','Yetki özel çıkar için kullanılamaz.',['kişisel kazanç','parti finansmanı','özel husumet']],
  [2,'expropriation','Kamulaştırma bedelinde genel kural gerçek karşılığın ____ ödenmesidir.','peşin','Anayasal istisnalar ayrıca düzenlenir.',['sınırsız taksitle','sembolik olarak','isteğe bağlı']],
 ],
 flashcard: [
  [1,'classification','Hizmet malı: kamu hizmetine tahsis','Okul, adliye ve hastane gibi kamu hizmetinin yürütülmesine ayrılmış mallardır.','Örnekte tahsis şartı vardır.'],
  [1,'classification','Orta malı: ortak kullanım','Yol ve meydan gibi halkın ortak yararlanmasına ayrılan mallardır.','İdarenin personeliyle doğrudan hizmet sunmasıyla aynı tasnif değildir.'],
  [1,'classification','İdarenin özel malı','İdarenin mülkiyetinde olup kamu hizmetine veya ortak kullanıma tahsis edilmeyen, özel mülkiyet rejimine elverişli maldır.','Haciz ve satış için ilgili özel hükümler ayrıca incelenir.'],
  [1,'expropriation','Kamulaştırma: hangi mal, hangi amaç?','Özel mülkiyetteki taşınmazın kamu yararı için kanuni usulle edinilmesidir.','Devlet ve kamu tüzel kişileri yetkilerini mevzuat sınırında kullanır.'],
  [1,'expropriation','Kısmi kamulaştırma mümkündür','Taşınmazın tamamı yerine gerekli kısmı kamulaştırılabilir.','Kalan kısmın durumu ve bedel hesabı ayrıca kanunda düzenlenir.'],
  [1,'expropriation','Bedel: kural ve istisnayı ayır','Gerçek karşılığın peşin ödenmesi kuraldır. Anayasa’nın belirlediği hâllerde kanun taksitlendirme öngörebilir.','Taksit tüm kamulaştırmalar için serbest seçim değildir.'],
 ],
 recall: [
  [1,'classification','Tahsisli kamu hastanesinin klasik mal grubunu söyle.','Hizmet malı.','Tahsis bilgisi önemlidir.'],
  [1,'classification','Ortak kullanıma ayrılmış meydanın grubunu hatırla.','Orta malı.','Halkın ortak yararlanması esastır.'],
  [2,'classification','İdare mülkiyeti neden tek başına malın bütün hukuki rejimini göstermez?','İdarenin özel malları ile kamu malı rejimindeki mallar farklı olabilir.','Tahsis ve özel kanun hükümleri incelenir.'],
  [1,'expropriation','Kamulaştırmanın konu ve amaç koşullarını söyle.','Özel mülkiyetteki taşınmaz ve kamu yararı.','Usul ve bedel şartları da vardır.'],
  [1,'expropriation','Taşınmazın yalnız bir bölümünün alınmasının adını hatırla.','Kısmi kamulaştırma.','Anayasal yetki bir kısmı da kapsar.'],
  [2,'expropriation','Kamulaştırma bedeli ödeme kuralını hatırla.','Gerçek karşılığın peşin ödenmesi; belirli anayasal hâllerde kanuni taksit istisnası.','Genel kural ve istisna aynılaştırılmaz.'],
 ],
 compass: [
  [1,'classification','Kamuya ait binanın devlet okulu olarak tahsis edildiği açıkça belirtiliyor. Hangi tasnif yapılır?','Hizmet malı','Tahsisli eğitim hizmeti binasıdır.',['Orta malı','Sahipsiz mal','İdarenin özel malı','Özel kişiye ait taşınır']],
  [2,'classification','Envanterdeki meydan herkesin ortak kullanımına ayrılmış. Editör “hizmet malı” yazmış. Hangi düzeltme daha uygundur?','Orta malı olarak sınıflandırılmalıdır.','Ortak yararlanma tasnifi hizmete özgülenmiş binadan ayrılır.',['Mutlaka sahipsiz maldır.','Özel kişinin malıdır.','Her meydan ticari stoktur.','Kamulaştırma bedeli sayılır.']],
  [2,'classification','Yalnız “taşınmaz belediyeye ait” bilgisi var. Bütün hukuki rejim için yeterli mi?','Hayır; tahsis, kullanım ve ilgili özel hükümler de incelenmelidir.','Mülkiyet kamu malı/özel mal ayrımını tek başına çözmez.',['Evet; tüm belediye malları her durumda orta malıdır.','Evet; tüm belediye malları her durumda sahipsizdir.','Evet; belediye hiçbir taşınmaza sahip olamaz.','Hayır; mülkiyet bilgisi hiçbir zaman önemli değildir.']],
  [1,'expropriation','Yol için özel arazinin dar bir bölümü gerekiyor. Hangi anayasal yaklaşım doğrudur?','Kanuni şartlarla yalnız gerekli kısım kamulaştırılabilir.','Tamamının alınması zorunlu değildir.',['Arazi her durumda bütünüyle alınmalıdır.','Bedel hiçbir durumda ödenmez.','Kamu yararı aranmaksızın işlem yapılabilir.','Kısmi kamulaştırma sadece araçlara uygulanır.']],
  [2,'expropriation','Bir görevli “kamulaştırma kamu yararı taşımasa da mülkiyet edinmenin kolay yoludur” diyor. Doğru cevap hangisidir?','Kamu yararı anayasal koşuldur.','Kamulaştırma özel çıkar için genel mal edinme yöntemi değildir.',['Bedel ödendiğinde kamu yararı hiç aranmaz.','Kamu yararı yalnız taşınırlarda aranır.','Kamulaştırma yalnız özel şirketçe yapılır.','Kamu yararı yalnız düzenleyici işlem olabilir.']],
  [3,'expropriation','İdare bütün bedelleri kanuni istisna araştırmadan taksite bağlamak istiyor. Hangi kontrol gerekir?','Peşin ödeme kuralı ve taksitlendirmeye izin veren özel şartlar incelenmelidir.','Taksit genel ve sınırsız bir yetki değildir.',['Taksit her durumda sınırsızdır.','Gerçek karşılığın belirlenmesine gerek yoktur.','Kamulaştırma bedeli yalnız sembolik olmalıdır.','Ödeme yöntemi hiçbir hukuki kurala bağlı değildir.']],
 ],
});

export const personnel = expansion('personnel', 'İdare Hukuku', 'Kamu görevlileri ve disiplin güvenceleri', 'admin', [
 ['principles','PDF s.68–71; Çıtlak PDF s.34–36; 657 m.3 ve 54','Sınıflandırma, kariyer, liyakat ve adaylık. Güncel genel kanun karşılaştırması yayın öncesi tekrar yapılmalı.'],
 ['guarantees','PDF s.83–85; Çıtlak PDF s.41–43; Anayasa m.129','Savunma, disiplin denetimi ve görevden uzaklaştırmanın tedbir niteliği.'],
], {
 quiz: [
  [1,'principles','657 sayılı Kanun’daki, görevleri ve memurları mesleklere ve görevin gerektirdiği niteliklere göre gruplandırma ilkesi aşağıdakilerden hangisidir?','Sınıflandırma','Hizmetlerin ve personelin niteliklere göre sınıflara ayrılmasıdır.',['Kariyer','Liyakat','Vesayet','Öngörülmezlik']],
  [2,'principles','Memurun yetişme şartlarına uygun biçimde kendi sınıfında en yüksek derecelere ilerleme imkânının sağlanması hangi ilkeyle ilgilidir?','Kariyer','Meslek içinde gelişim ve ilerleme imkânı kariyerdir.',['Sınıflandırma','Liyakat','İdari vesayet','Yetki genişliği']],
  [2,'principles','Memurluğa giriş ve ilerlemede bilgi ve yeteneğin esas alınması hangi ilkeyi ifade eder?','Liyakat','Göreve uygun yeterlik ölçütleriyle değerlendirme esas alınır.',['Kariyer','Sınıflandırma','Süreklilik','Emanet']],
  [2,'principles','657 sayılı Kanun’daki adaylık süresi için aşağıdaki aralıklardan hangisi öngörülür?','Bir yıldan az, iki yıldan çok olamaz.','Adaylık alt ve üst sınırlı bir dönemdir.',['Altı aydan az, bir yıldan çok olamaz.','İki yıldan az, üç yıldan çok olamaz.','Üç aydan az, altı aydan çok olamaz.','Süre sınırsızdır.']],
  [2,'guarantees','Devlet memuruna disiplin cezası verilmeden önce tanınması gereken temel usul güvencesi aşağıdakilerden hangisidir?','Savunma hakkı','Anayasa m.129 savunma alınmadan disiplin cezasını yasaklar.',['Seçimle göreve gelme','Mutlaka arabuluculuk','İmtiyaz sözleşmesi yapma','Her durumda jüri kararı']],
  [2,'guarantees','Görevi başında kalmasında sakınca görülen memur hakkında alınan görevden uzaklaştırma aşağıdaki niteliklerden hangisini taşır?','İhtiyati tedbir','Görevden uzaklaştırma tek başına disiplin cezası değildir.',['Devlet memurluğundan çıkarma cezası','Kademe ilerlemesinin durdurulması cezası','Kınama cezası','Aylıktan kesme cezası']],
 ],
 trueFalse: [
  [1,'principles','Sınıflandırma, kariyer ve liyakat memurluk rejiminin temel ilkeleridir.','true','Üç ilke farklı yönleri düzenler.'],
  [2,'principles','Bilgi ve yeteneğe göre seçme ve ilerleme, yalnız sınıflandırma ilkesinin tanımıdır.','false','Bu anlatım liyakatle ilgilidir.'],
  [2,'principles','Kariyer, memurun sınıfı içinde yetişmesi ve ilerlemesine ilişkindir.','true','Yeterlik esaslı seçim ilkesiyle karıştırılmaz.'],
  [2,'principles','Adaylık döneminin alt ve üst sınırı bulunmaz.','false','Kaynak ve 657 m.54 bir–iki yıl sınırını öngörür.'],
  [1,'guarantees','Görevden uzaklaştırma, tek başına memurluktan çıkarma cezası sayılır.','false','İhtiyati tedbirdir; statüyü kendiliğinden sona erdirmez.'],
  [2,'guarantees','Disiplin cezası için savunma güvencesi, fiilin sabit olduğu düşüncesiyle kaldırılabilir.','false','Maddi değerlendirme usul güvencesini ortadan kaldırmaz.'],
 ],
 fillBlank: [
  [1,'principles','Görevlerin nitelik ve mesleklere göre gruplandırılması ____ ilkesidir.','sınıflandırma','Hizmet sınıfları bu çerçevede düşünülür.',['kariyer','liyakat','vesayet']],
  [1,'principles','Memurun sınıfı içinde yetişip ilerleme imkânı ____ ilkesiyle ilgilidir.','kariyer','Mesleki gelişim ve ilerleme boyutudur.',['sınıflandırma','vesayet','iltizam']],
  [1,'principles','Bilgi ve yeteneği girişte ve ilerlemede esas alan ilke ____ ilkesidir.','liyakat','Göreve uygun yeterlik esas alınır.',['kariyer','sınıflandırma','emanet']],
  [2,'principles','Adaylık süresi bir yıldan az ve ____ yıldan çok olamaz.','iki','657 m.54 kapsamında aralık bir–iki yıldır.',['üç','dört','beş']],
  [1,'guarantees','Disiplin cezası verilmeden önce memura ____ hakkı tanınmalıdır.','savunma','Anayasal usul güvencesidir.',['imtiyaz','vesayet','tahkim']],
  [1,'guarantees','Görevden uzaklaştırma bir disiplin cezası değil, ____ tedbirdir.','ihtiyati','Soruşturma veya kovuşturma şartları ayrıca değerlendirilir.',['kurucu ceza','yasama','düzenleyici']],
 ],
 flashcard: [
  [1,'principles','Sınıflandırma: göreve göre grup','Hizmetler ve memurlar, görevin nitelikleri ve meslekler dikkate alınarak sınıflandırılır.','Kariyer ve liyakat ayrı ilkelerdir.'],
  [1,'principles','Kariyer: meslek içinde ilerleme','Memura yetişme şartlarına uygun biçimde kendi sınıfı içinde ilerleme imkânı sağlanır.','İlerleme için gerekli diğer kanuni şartlar korunur.'],
  [1,'principles','Liyakat: bilgi ve yetenek','Memurluğa girişte ve ilerlemede göreve uygun bilgi ve yetenek esas alınır.','Kişisel yakınlık liyakatin yerine geçmez.'],
  [1,'principles','Adaylık: süre sınırları','657 m.54’e göre adaylık bir yıldan az, iki yıldan çok olamaz.','Özel statülerin kendi hükümleri ayrıca incelenir.'],
  [1,'guarantees','Disiplinde savunma','Memur hakkında savunması alınmadan disiplin cezası verilemez.','Usul güvencesi, suçlamanın esasıyla aynı değildir.'],
  [1,'guarantees','Görevden uzaklaştırma: tedbir','Görevde kalması sakıncalı görülen memur için ihtiyati tedbirdir; tek başına disiplin cezası değildir.','Memurluktan çıkarma ve tedbir birbirine karıştırılmaz.'],
 ],
 recall: [
  [1,'principles','657’deki üç temel ilkeyi hatırla.','Sınıflandırma, kariyer ve liyakat.','Her birinin işlevini ayrı düşün.'],
  [2,'principles','Meslek içinde ilerleme ile yeterliğe dayalı seçimin ilkeleri hangileridir?','Kariyer ve liyakat.','Kariyer gelişim; liyakat uygun yeterlik boyutudur.'],
  [1,'principles','Görevin niteliğine göre sınıflara ayırma ilkesinin adını söyle.','Sınıflandırma.','Hizmet sınıflarıyla ilgilidir.'],
  [2,'principles','Genel adaylık süresinin alt ve üst sınırını söyle.','Bir yıl ve iki yıl.','657 m.54 esas alınmıştır.'],
  [1,'guarantees','Disiplin cezası öncesindeki anayasal usul güvencesini hatırla.','Savunma hakkı.','İddianın sabitliği güvencenin yerini tutmaz.'],
  [1,'guarantees','Görevden uzaklaştırmanın ceza mı tedbir mi olduğunu söyle.','İhtiyati tedbir.','Tek başına memurluğu sona erdiren disiplin cezası değildir.'],
 ],
 compass: [
  [1,'principles','Bir eğitim notu meslekleri niteliklerine göre gruplandırmayı kariyer olarak yazmış. Düzeltme hangisidir?','Bu tanım sınıflandırmaya aittir.','Kariyer sınıf içinde gelişim ve ilerlemeyle ilgilidir.',['Tanım yalnız vesayete aittir.','Tanım yalnız resen icraya aittir.','Tanım yalnız imtiyaza aittir.','Hiçbir ilke bu gruplandırmayla ilgili değildir.']],
  [2,'principles','Personel planı, yetişen memurun sınıfında üst derecelere ilerleyebilmesini amaçlıyor. İlkesel dayanak hangisidir?','Kariyer','Meslek içi gelişim ve ilerleme imkânı düzenlenmektedir.',['Vesayet','İltizam','Yetki genişliği','Öngörülmezlik']],
  [2,'principles','Aday değerlendirmesinde bilgi ve yetenek yerine kişisel yakınlık belirleyici oluyor. Hangi ilke özellikle zedelenir?','Liyakat','Yeterliğe dayalı değerlendirme terk edilmiştir.',['Müşterek emanet','Yerindelik','İcrailik','Yetki devri']],
  [2,'principles','Genel adaylık rejiminde başlangıçta üç yıllık adaylık öngörülüyor. Kaynak karşılaştırmasında ne yapılmalıdır?','657 m.54’teki iki yıllık üst sınıra aykırılık kontrol edilmelidir.','Özel bir rejim verilmemiştir; genel kanuni aralık esastır.',['Her süre sınırsız biçimde seçilebilir.','Adaylık en az beş yıl olmalıdır.','Adaylık yalnız seçim dönemine eşittir.','Süre yalnız memurun isteğine bağlıdır.']],
  [1,'guarantees','Yetkili makam savunma tanımadan ceza vermek istiyor. Doğru işlem yaklaşımı hangisidir?','Kanuni savunma süreci işletilmelidir.','Disiplin yaptırımı usul güvencesine tabidir.',['Savunma yalnız beraat edenlere tanınır.','Savunma sadece belediye başkanlarına tanınır.','Savunma talebi her durumda cezayı ağırlaştırır.','Savunma tek yanlılığı kaldırdığı için alınamaz.']],
  [2,'guarantees','Uzaklaştırılan memurun kaydına doğrudan “memurluktan çıkarıldı” yazılıyor. Doğru düzeltme hangisidir?','Tedbir ile çıkarma cezası ayrı kaydedilmelidir.','Görevden uzaklaştırma tek başına memurluk statüsünü sona erdirmez.',['Her tedbir aynı zamanda çıkarma cezasıdır.','Uzaklaştırma yalnız uyarma cezasıdır.','Tedbir yalnız özel şirketlerde uygulanır.','Görevden uzaklaştırma mutlaka emekliliktir.']],
 ],
});

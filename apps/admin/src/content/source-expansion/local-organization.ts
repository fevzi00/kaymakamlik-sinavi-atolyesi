import { expansion } from './shared.ts';

export const local = expansion('local-new','Türkiye’de Mahalli İdareler','Büyükşehir, köy ve mahallî idare birlikleri','local',[
 ['metro','PDF s.75–77; Poyraz PDF s.133–139','Büyükşehirde iki kademeli örgütlenme ve koordinasyon; 5216 sayılı özel rejim. Eski belediye sayıları kullanılmadı.'],
 ['village','PDF s.78–79; Poyraz PDF s.140–141','Köy derneği, muhtar ve ihtiyar meclisi; mahalle ve birlik ayrımı. Seçki tüm bölümlerin metnini içermiyor.'],
], {
 quiz:[
  [1,'metro','Büyükşehir belediyeleri için özel düzenlemeler getiren temel kanun aşağıdakilerden hangisidir?','5216 sayılı Kanun','5393 genel belediye düzeniyle birlikte, büyükşehirde özel 5216 hükümleri dikkate alınır.',['5302 sayılı Kanun','442 sayılı Kanun','5442 sayılı Kanun','5355 sayılı Kanun']],
  [2,'metro','Büyükşehirde şehir bütününü ilgilendiren hizmetlerle ilçe ölçeğindeki hizmetlerin birlikte yürütülmesi hangi örgütlenme anlayışını yansıtır?','İki kademeli belediye örgütlenmesi','Büyükşehir ve ilçe belediyeleri arasında kanuni görev paylaşımı ve koordinasyon vardır.',['Tek köy idaresi','Bütün belediyelerin özel şirkete dönüşmesi','Yalnız ilçe genel idaresi','Yalnız merkezî bakanlık teşkilatı']],
  [2,'metro','Büyükşehir ve ilçe belediyeleri aynı coğrafi alanda faaliyet gösterebildiğine göre görev uyuşmazlığında özellikle ne incelenmelidir?','Hizmetin konusu bakımından kanuni görev paylaşımı','İç içe sınırlar, yalnız coğrafi ayrımı yeterli kılmaz; hizmet türüne göre kanuni görevler önemlidir.',['Yalnız belediye başkanlarının yaşı','Yalnız nüfusun doğum yeri','Yalnız meclis binasının rengi','Yalnız ilk seçimin tarihi']],
  [1,'village','Seçme hakkına sahip kadın ve erkek köylülerin oluşturduğu köy organı aşağıdakilerden hangisidir?','Köy derneği','Köy derneği sıradan özel hukuk derneği değildir; seçmenlerden oluşan köy organıdır.',['İl genel meclisi','Belediye encümeni','İlçe idare kurulu','Büyükşehir meclisi']],
  [2,'village','Köy idaresinin organları aşağıdakilerden hangisinde birlikte verilmiştir?','Köy derneği, ihtiyar meclisi ve muhtar','Kaynağın organ tasnifi esas alınmıştır; merkezî idarenin kurullarıyla karıştırılmaz.',['Belediye meclisi, encümen ve vali','İl genel meclisi, il encümeni ve muhtar','İlçe idare kurulu, vali ve kaymakam','Genel sekreter, bakan ve ihtiyar meclisi']],
  [2,'village','Birden fazla mahallî idarenin bazı hizmetleri ortak yürütmek üzere oluşturduğu kamu tüzel kişisi aşağıdakilerden hangisidir?','Mahallî idare birliği','Ortak hizmet amacı ve ayrı kamu tüzel kişiliği söz konusudur.',['Mahalle','İlçe genel idaresi','Bakanlık taşra şubesi','Özel hukuk derneği']],
 ],
 trueFalse:[
  [1,'metro','Büyükşehir için özel 5216 hükümleri incelenmeden yalnız genel belediye hükümleriyle bütün sorunlar çözülebilir.','false','Özel rejim öncelikle dikkate alınır.'],
  [2,'metro','Büyükşehir modeli şehir ölçeği koordinasyonu ile ilçe ölçeği hizmetlerini birlikte düzenler.','true','İki kademe arasında kanuni görev paylaşımı vardır.'],
  [2,'metro','Büyükşehir ve ilçe belediyeleri arasında her görev uyuşmazlığı yalnız coğrafi sınırla çözülebilir.','false','İç içe alanda konu bakımından görev paylaşımı önemlidir.'],
  [1,'village','Köy derneği, seçme hakkına sahip köylülerden oluşan bir köy organıdır.','true','Özel dernek üyeliği gibi tanımlanmaz.'],
  [1,'village','Kaymakam, köy idaresinin üç organından biridir.','false','Köy organları muhtar, ihtiyar meclisi ve köy derneğidir.'],
  [2,'village','Mahallî idare birliği ile belediye içindeki mahalle aynı kamu tüzel kişisidir.','false','Mahalle ayrı mahallî idare kamu tüzel kişisi değildir; birlik farklı yapıdır.'],
 ],
 fillBlank:[
  [1,'metro','Büyükşehir belediyelerinin özel rejiminin temel kanunu ____ sayılı Kanun’dur.','5216','Genel belediye kanunu 5393’le karıştırılmaz.',['5302','442','5442']],
  [1,'metro','Büyükşehir modelinde şehir ölçeği ile ____ belediyeleri birlikte örgütlenir.','ilçe','İki kademeli belediye yapısıdır.',['bakanlık','yargı','köy derneği']],
  [2,'metro','İç içe belediye alanında hizmetin ____ bakımından görev paylaşımı önem taşır.','konusu','Yalnız yer bakımından değerlendirme yeterli olmayabilir.',['başkanının yaşı','bina rengi','eski seçim günü']],
  [1,'village','Köy seçmenlerinin oluşturduğu organ köy ____ olarak adlandırılır.','derneği','Seçme hakkına sahip köylülerden oluşur.',['encümeni','genel sekreterliği','idare kurulu']],
  [1,'village','Köy idaresinin başı ____dır.','muhtar','Köy organları ile merkezî idarenin organları ayrıdır.',['vali','kaymakam','bakan']],
  [2,'village','Mahallî idarelerin bazı hizmetleri ortak yürütmek için oluşturduğu kamu tüzel kişisi mahallî idare ____dir.','birliği','Birlik ile mahalle aynı yapı değildir.',['mahallesi','şubesi','özel derneği']],
 ],
 flashcard:[
  [1,'metro','Büyükşehir: özel rejimi unutma','5216 büyükşehir için özel hükümler getirir; ilgili genel belediye hükümleriyle birlikte değerlendirilir.','5393’ten seçilmiş sorular büyükşehir kapsamını tamamlamaz.'],
  [1,'metro','İki kademe: şehir ve ilçe','Şehir bütününe yönelik koordinasyon ile ilçe ölçeğindeki hizmetler birlikte örgütlenir.','Görevler kanuna göre paylaşılır.'],
  [1,'metro','Aynı alan, farklı görev','Büyükşehir ve ilçe belediyesi sınırları iç içe olabilir. Yetki paylaşımında hizmetin konusu önemlidir.','Yalnız coğrafi sınır bütün uyuşmazlıkları çözmez.'],
  [1,'village','Köy derneği: seçmenler','Seçme hakkına sahip kadın ve erkek köylülerden oluşur.','Sıradan bir gönüllü özel dernek değildir.'],
  [1,'village','Köyün üç organı','Köy derneği, ihtiyar meclisi ve muhtar.','Vali ve kaymakam merkezî idare görevleriyle ayrıca ilişkilidir.'],
  [1,'village','Birlik ve mahalle ayrımı','Mahallî idare birliği ortak hizmetler için kamu tüzel kişisidir. Mahalle ayrı bir mahallî idare kamu tüzel kişisi değildir.','İsim benzerliği hukuki statüyü eşitlemez.'],
 ],
 recall:[
  [1,'metro','Büyükşehir özel kanununun numarasını söyle.','5216.','5302 il özel idaresine ilişkindir.'],
  [1,'metro','Büyükşehir modelinin iki belediye kademesini hatırla.','Büyükşehir ve büyükşehir ilçe belediyeleri.','Merkezî ilçe idaresi ile ilçe belediyesi ayrıdır.'],
  [2,'metro','Aynı alanda hizmet yetkisini ayırırken hangi ölçüt önem kazanır?','Hizmetin konusu bakımından kanuni görev paylaşımı.','Coğrafi sınırlar iç içe olabilir.'],
  [1,'village','Köy derneğini kimler oluşturur?','Seçme hakkı bulunan kadın ve erkek köylüler.','Özel üyelik derneği değildir.'],
  [1,'village','Köyün organlarını birlikte söyle.','Muhtar, ihtiyar meclisi ve köy derneği.','İlçe idare kurulu köy organı değildir.'],
  [2,'village','Ortak hizmet için oluşturulan mahallî kamu tüzel kişisinin adını hatırla.','Mahallî idare birliği.','Mahalleyle aynılaştırılmaz.'],
 ],
 compass:[
  [1,'metro','Büyükşehir sorusuna yalnız 5302 il özel idaresi hükümleri kaynak gösterilmiş. İlk düzeltme hangisidir?','Büyükşehir için 5216 özel hükümleri esas alınmalıdır.','Farklı mahallî idare türlerinin rejimleri ayrılır.',['Bütün türlerde yalnız 442 uygulanmalıdır.','Büyükşehirde hiçbir kanun uygulanmaz.','Yalnız özel dernek tüzüğü uygulanmalıdır.','5302 her durumda tek büyükşehir kanunudur.']],
  [2,'metro','Şehir çapındaki hizmet bütünlüğü ile yakın ilçe hizmetleri birlikte planlanacak. Kavramsal çerçeve hangisidir?','İki kademe arasında kanuni görev paylaşımı ve koordinasyon','Şehir bütünü ile ilçe ölçeği birbirini tamamlar.',['Bütün belediyelerin özel şirkete dönüşmesi','Köy derneğinin bakanlık olması','İlçelerin yargı organı olması','Her görevin yalnız kaymakamlığa verilmesi']],
  [3,'metro','Aynı yerde hem büyükşehir hem ilçe belediyesi var. “Aynı yerde olduklarından aynı tüm görevler vardır” notunu nasıl düzeltirsin?','Aynı alan, konu bakımından farklı kanuni görevleri dışlamaz.','İç içe sınır ile görev çakışması aynı değildir.',['Aynı yerde yalnız bir kamu tüzel kişisi olabilir.','İlçe belediyesi her durumda ortadan kalkmıştır.','Büyükşehir hiçbir hizmet yürütemez.','Görev paylaşımı yalnız bina uzaklığına bağlıdır.']],
  [1,'village','Bir ders kartı köy derneğini yalnız bağışçıların üye olduğu özel dernek diye tanımlıyor. Düzeltme hangisidir?','Seçme hakkı olan köylülerden oluşan köy organıdır.','Kanuni organ ile özel dernek ayrımıdır.',['Yalnız il genel meclisi üyelerinden oluşur.','Yalnız kamu personelinden oluşur.','Yalnız belediye başkanlarından oluşur.','Yalnız bakan yardımcılarından oluşur.']],
  [2,'village','Köy organlarına kaymakam eklenmiş, ihtiyar meclisi çıkarılmış. Doğru liste hangisidir?','Muhtar, ihtiyar meclisi ve köy derneği','Merkezî idare ile köy organı karıştırılmıştır.',['Vali, kaymakam ve belediye başkanı','İl encümeni, vali ve bakan','Belediye encümeni, genel sekreter ve kaymakam','Bakan, il genel meclisi ve muhtar']],
  [2,'village','İki belediye ortak hizmet için ayrı kamu tüzel kişiliği oluşturmak istiyor. Hangi yapı incelenmelidir?','Mahallî idare birliği','Kuruluş şartları ayrıca ilgili mevzuata göre değerlendirilir.',['Sıradan mahalle','İlçe genel idaresi','Cumhurbaşkanlığı bürosu','Ceza mahkemesi']],
 ],
});

export const organization = expansion('organization','Türkiye’nin İdari Yapısı','Merkez, yardımcı kuruluşlar ve hizmet kuruluşları','admin',[
 ['advisory','PDF s.103–105; Anayasa m.118, 155 ve 160','Danıştayın yargısal/istişari görevleri, Sayıştayın TBMM adına denetimi, MGK tavsiyeleri.'],
 ['specialization','PDF s.142–145; Anayasa m.130 ve 135','Hizmet yönünden yerinden yönetim, üniversite ve meslek kuruluşları. Güncel kurum sayısı/bağlılık listesi kullanılmadı.'],
], {
 quiz:[
  [2,'advisory','Danıştayın görevleri bakımından aşağıdaki ifadelerden hangisi doğrudur?','Yargısal görevleri yanında kanunda ve Anayasa’da belirtilen istişari görevleri de vardır.','Danıştay yalnız danışma kurulu değildir; yargı işlevi de vardır.',['Yalnız belediye bütçelerini hazırlar.','Hiçbir yargısal görev yapamaz.','Yalnız işçi ücretlerini belirler.','Bütün özel şirketleri yönetir.']],
  [2,'advisory','Sayıştayın anayasal denetim görevi hangi organ adına yürütülür?','Türkiye Büyük Millet Meclisi','Anayasa m.160 kamu hesaplarının TBMM adına denetimini düzenler.',['Cumhurbaşkanı yardımcısı','Millî Güvenlik Kurulu','Avrupa Konseyi','İl idare kurulu']],
  [2,'advisory','Millî Güvenlik Kurulunun millî güvenlik siyasetiyle ilgili kararlarının anayasal niteliği aşağıdakilerden hangisidir?','Tavsiye niteliği','MGK kararları yasama işlemi veya mahkeme hükmü değildir.',['Kanun niteliği','Kesin mahkeme hükmü','Belediye bütçesi','Özel hukuk sözleşmesi']],
  [2,'specialization','Belirli uzmanlık hizmetinin devlet tüzel kişiliği dışında ayrı kamu tüzel kişiliğiyle örgütlenmesi hangi yönetim yaklaşımıdır?','Hizmet yönünden yerinden yönetim','Yerel halkın genel ortak ihtiyaçları için yerinden yönetimden farklıdır.',['Yetki genişliği','Salt hiyerarşik devir','Yer yönünden merkezden yönetim','Özel sektör serbestliği']],
  [2,'specialization','Anayasa’da kamu tüzel kişiliği ve bilimsel özerklikle düzenlenen devlet üniversiteleri hangi özellikleriyle ayrılır?','Uzmanlaşmış bilimsel hizmet kuruluşu olmaları','Coğrafi yerel yönetim olmaları değil, yükseköğretim hizmeti esastır.',['Köy derneği olmaları','İlçe genel idaresi olmaları','Her durumda özel şirket olmaları','Bakanlık taşra şubesi olmaları']],
  [2,'specialization','Kamu kurumu niteliğindeki meslek kuruluşlarının organ seçimlerinde aşağıdakilerden hangisi aday gösteremez?','Siyasi partiler','Anayasa m.135 meslek kuruluşu organ seçimlerinde bu yasağı öngörür.',['Şartları taşıyan meslek mensupları','Kuruluşun seçilme yeterliğine sahip üyeleri','Kanuni koşulları sağlayan adaylar','İlgili meslek kuruluşuna kayıtlı uygun üyeler']],
 ],
 trueFalse:[
  [2,'advisory','Danıştayın yalnız danışma görevi vardır; hiçbir yargı görevi bulunmaz.','false','Yargısal ve belirli istişari görevleri vardır.'],
  [1,'advisory','Sayıştay kamu hesaplarının anayasal denetimini TBMM adına yürütür.','true','Anayasa m.160’taki görevdir.'],
  [2,'advisory','MGK tavsiyesi, tek başına TBMM kanunu niteliğindedir.','false','Tavsiye ile yasama işlemi ayrıdır.'],
  [2,'specialization','Hizmet yönünden yerinden yönetimde belirli uzmanlık hizmeti için ayrı örgütlenme esastır.','true','Yer yönünden yerinden yönetimle özdeş değildir.'],
  [2,'specialization','Devlet üniversitesinin bulunduğu il, onu kendiliğinden il özel idaresine dönüştürür.','false','Hizmetin niteliği ve kamu tüzel kişiliği farklıdır.'],
  [2,'specialization','Siyasi partiler meslek kuruluşu organ seçimlerinde aday gösterebilir.','false','Anayasa m.135’teki yasağa aykırıdır.'],
 ],
 fillBlank:[
  [2,'advisory','İdari yargı görevi yanında belirli istişari görevleri de olan yüksek mahkeme ____dır.','Danıştay','Yalnız görüş bildiren sıradan kurul değildir.',['Yargıtay','Sayıştay','MGK']],
  [1,'advisory','Sayıştay denetimini ____ adına yürütür.','TBMM','Anayasa m.160 esas alınır.',['MGK','AYM','İl idare kurulu']],
  [1,'advisory','MGK kararlarının anayasal niteliği ____dir.','tavsiye','Kanun veya mahkeme hükmü değildir.',['kanun','yargı hükmü','belediye bütçesi']],
  [2,'specialization','Belirli uzmanlık alanının ayrı kamu tüzel kişisiyle örgütlenmesi ____ yönünden yerinden yönetimdir.','hizmet','Mahallî genel ihtiyaçlarla aynı değildir.',['yer','seçim','hiyerarşi']],
  [1,'specialization','Devlet üniversitelerinin anayasal özerklik türü ____ özerkliktir.','bilimsel','Anayasa m.130’daki niteliktir.',['siyasi egemenlik','diplomatik','yargısal temyiz']],
  [2,'specialization','Meslek kuruluşu organ seçimlerinde ____ partiler aday gösteremez.','siyasi','Anayasal özel kuraldır.',['mesleki','bilimsel','kültürel']],
 ],
 flashcard:[
  [1,'advisory','Danıştay: iki işlev','İdari yargı görevleri ve mevzuatın belirlediği istişari görevleri bulunur.','Görüş bildirmesi onu yalnız danışma kurulu yapmaz.'],
  [1,'advisory','Sayıştay: kimin adına?','Kamu hesaplarını TBMM adına denetler ve kanuni görevleri kapsamında hesapları hükme bağlar.','Denetim alanının bütün istisnaları bu kartta sayılmaz.'],
  [1,'advisory','MGK: tavsiye kararı','Millî güvenlik siyaseti konularında anayasal görevleri kapsamında tavsiyeler bildirir.','Tavsiye doğrudan kanun değildir.'],
  [1,'specialization','Hizmet yerinden yönetimi','Belirli uzmanlık hizmeti ayrı kamu tüzel kişiliği ve örgütle yürütülür.','Mahallî ihtiyaçları karşılayan yerel idarelerden farklı ölçüte dayanır.'],
  [1,'specialization','Devlet üniversitesi','Kamu tüzel kişiliği ve bilimsel özerkliği olan yükseköğretim kuruluşudur.','Bulunduğu il onu il özel idaresi yapmaz.'],
  [1,'specialization','Meslek kuruluşu seçimi','Kamu kurumu niteliğindeki meslek kuruluşlarının organ seçimlerinde siyasi partiler aday gösteremez.','Meslek kuruluşu siyasi parti organı değildir.'],
 ],
 recall:[
  [2,'advisory','Danıştayın yargı dışındaki belirtilen işlevinin adını söyle.','İstişari görev, yani görüş bildirme.','Kanuni kapsamıyla sınırlıdır.'],
  [1,'advisory','Sayıştayın adına denetim yaptığı organı hatırla.','TBMM.','Denetimi bakanlık iç denetimiyle eşitleme.'],
  [1,'advisory','MGK kararının anayasal niteliğini söyle.','Tavsiye.','Yasama işlemi değildir.'],
  [2,'specialization','Uzmanlık hizmetinin ayrı kamu kişisinde örgütlenmesinin adını hatırla.','Hizmet yönünden yerinden yönetim.','Yer yönünden yönetimden ayrılır.'],
  [1,'specialization','Devlet üniversitesinin Anayasa’daki özerklik niteliğini söyle.','Bilimsel özerklik.','Anayasa m.130 esastır.'],
  [2,'specialization','Meslek kuruluşu organ seçimine aday gösteremeyen siyasi yapıyı hatırla.','Siyasi partiler.','Anayasa m.135 özel yasağıdır.'],
 ],
 compass:[
  [2,'advisory','Danıştay görüş bildirdiği için yüksek mahkeme olmadığı yazılmış. Düzeltme hangisidir?','İstişari görev, yargısal görevlerinin varlığını ortadan kaldırmaz.','Aynı kuruluş farklı anayasal görevler yapabilir.',['Görüş bildiren bütün kuruluşlar mahkeme olamaz.','Danıştay yalnız belediye meclisidir.','Danıştay yalnız meslek odasıdır.','Danıştay yalnız bütçe şirketidir.']],
  [1,'advisory','Hesap denetimi kartında Sayıştayın MGK adına çalıştığı yazıyor. Hangi organla değiştirilmelidir?','TBMM','Anayasal denetim görevi TBMM adınadır.',['İl idare kurulu','AYM','Avrupa Birliği','Belediye başkanlığı']],
  [2,'advisory','MGK tavsiyesinin “kendiliğinden kanun yürürlüğü kazanacağı” söyleniyor. Doğru değerlendirme hangisidir?','Tavsiye ile kanun ayrı hukuki işlemlerdir.','Kanun için yasama usulü gerekir.',['Her tavsiye doğrudan kanundur.','Her tavsiye özel hukuk sözleşmesidir.','Her tavsiye kesin ceza hükmüdür.','Her tavsiye belediye bütçesidir.']],
  [2,'specialization','Bir uzmanlık hizmeti ayrı kamu tüzel kişisine verilmiş; notta yalnız merkezî teşkilat şubesi deniyor. Hangi ayrım incelenir?','Hizmet yönünden yerinden yönetim ile merkezî idare birimi ayrımı','Ayrı kamu tüzel kişiliği belirleyici inceleme noktasıdır.',['Yalnız çalışanların yaş dağılımı','Yalnız binanın konumu','Yalnız ilk kira bedeli','Yalnız personelin ev adresi']],
  [2,'specialization','Bir devlet üniversitesi ilde bulunduğu için yerel yönetim diye etiketlenmiş. Düzeltme hangisidir?','Yükseköğretim hizmetine ilişkin ayrı kamu kuruluşudur.','Yerleşim yeri ile yönetim tasnifi aynı değildir.',['İldeki her kurum belediyedir.','Üniversite köy derneğidir.','Üniversite il genel meclisidir.','Üniversite yalnız bir mahalledir.']],
  [2,'specialization','Siyasi parti meslek kuruluşunun organ seçiminde aday listesi göstermek istiyor. Hangi anayasal kural uygulanır?','Siyasi partilerin aday gösterememesi','Meslek mensuplarının kanuni adaylığı ile siyasi parti listesi ayrılır.',['Partilerin sınırsız liste gösterme zorunluluğu','Seçim yerine otomatik parti ataması','Bütün adayların bakan tarafından seçilmesi','Yalnız belediye seçimi yapılması']],
 ],
});

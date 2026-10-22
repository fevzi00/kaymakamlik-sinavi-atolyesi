import {pack,section,adminPdf} from './shared.ts';
const village='https://altinekinkoruma.gov.tr/Home5/Mevzuat/1077';
const union='https://www.gabb.gov.tr/uploads/dokumanlar/mevzuatlar/1.5.5355_mahalli_idare_birlikleri_kanunu.pdf';
export const villageSpec=pack('village','Türkiye’de Mahalli İdareler','Köyde imece, salma, muhtar ve birlik üyeliği',adminPdf,village,{
 a:section('PDF s.140; 442 m.15, 20 ve salma ek hükümleri','Emek ve mali katkıyı, dernek ve meclisi ayırır.','İmece köy işinde birlikte emek katkısıdır; salma kanuni koşullarla mali katkıdır. Salma sınırsız gelir yaratma aracı değildir; ödeme gücü ve kanuni hizmet kapsamı önemlidir. Köy derneği seçme hakkı olan kadın ve erkek köylülerden oluşur; köy muhtarı ve ihtiyar meclisiyle aynı organ değildir.',village),
 b:section('PDF s.141; 442 m.36, 37, 40','Muhtarın devlet/köy işlevi ve denetim sınırını ayırır.','Muhtar köy idaresinin başı olmakla birlikte devlet işlerini de görür. Salgın hastalığı haber verme ve hükümete yardım, köy ortak işinin yürütülmesinden ayrılır. Kaymakam köylü faydasına olmayan muhtar kararını bozabilir; onun yerine kendiliğinden karar veremez.',village),
 c:section('PDF s.141; 5355 m.3–4','Birlik kuruluşu ile olağan üyeliği ayırır.','Birlik birden çok mahalli idarenin bazı hizmetleri birlikte görmek üzere kurduğu kamu tüzel kişisidir. Tüzük kesinleştikten sonra Cumhurbaşkanının izniyle kurulur. Kurulmuş birliğe olağan üyelik mahalli idare meclisinin başvurusu ve birlik meclisinin kabulüyle olur; tekrar Cumhurbaşkanı izni aranmaz. Kanundaki zorunlu katılma/ayrılma özel rejimi ayrıca incelenir.',union),
},{quiz:[
 [1,'a','Köy ortak işinde birlikte emek verilmesi hangi kavramdır?','İmece','Mali katkı niteliğindeki salmadan ayrılır.',['Salma','Kira geliri','Borçlanma','Taşınmaz satışı']],
 [1,'a','Köy derneği hangi gruptan oluşur?','Seçme hakkı olan kadın ve erkek köylüler','Yalnız seçilmiş birkaç üyeden oluşmaz.',['Yalnız muhtar ve imam','Yalnız belediye personeli','Yalnız ilçe idare kurulu üyeleri','Yalnız ihtiyar meclisinin seçilmiş üyeleri']],
 [1,'c','Mahalli idare birliği hangi hukuki niteliğe sahiptir?','Kamu tüzel kişisi','Özel amaçlı ortak hizmet kuruluşudur.',['Yalnız tüzel kişiliksiz mahalle','Her durumda özel şirket','Yalnız siyasi parti organı','Yalnız bakanlık şubesi']],
 [2,'a','Salma bakımından aşağıdakilerden hangisi doğrudur?','Kanuni hizmet ve mali katkı koşullarıyla sınırlıdır','Her amaçla sınırsız tahsilat değildir.',['Her amaçla sınırsız tahsil edilir','Yalnız bedeni çalışmanın diğer adıdır','Her durumda belediye vergisinin aynısıdır','Köy organlarından bağımsız özel bağıştır']],
 [2,'b','Salgın hastalıkların ilgili makamlara haber verilmesi muhtarın hangi işleviyle ilişkilidir?','Devlet işlerini görme işlevi','Köy işlevi yanında merkezî görevler vardır.',['Yalnız özel şirket temsilciliği','Yalnız belediye meclis üyeliği','Yalnız yargısal hakimlik','Yalnız siyasi parti yönetimi']],
 [2,'c','Birlik tüzüğü kesinleştikten sonra kuruluşta hangi izin aranır?','Cumhurbaşkanının izni','Olağan yeni üyelik farklıdır.',['Yalnız muhtarın izni','Yalnız birlik muhasebecisinin izni','Yalnız BEDK izni','Yalnız ilçe seçim kurulu izni']],
 [2,'c','Kurulmuş bir birliğe olağan üyelikte genel usul hangisidir?','Mahalli idare meclisinin başvurusu ve birlik meclisinin kabulü','Yeni kuruluş izni tekrar aranmaz; özel zorunlu katılma saklıdır.',['Yalnız bireysel dilekçeyle kendiliğinden üyelik','Her durumda Cumhurbaşkanının yeniden kuruluş izni','Yalnız komşu il muhtarının kararı','Yalnız mahkemenin bütçe onayı']],
 [3,'b','Kaymakam köylü faydasına olmayan muhtar kararını bozmuştur. 442 m.40 bakımından hangisi doğrudur?','Kaymakam bozabilir fakat yerine kendiliğinden karar veremez','Bozma yetkisi sınırsız yerine geçme değildir.',['Kaymakam zorunlu olarak yeni kararı kendisi verir','Muhtar bütün yetkilerini kaymakama devretmiş sayılır','Köy tüzel kişiliği kendiliğinden sona erer','Köy kararı her durumda mahkeme hükmü olur']],
 [3,'c','Mahalli idare birliğini bütün görevleri kapsayan belirsiz genel amaçla kurmak hakkında hangisi doğrudur?','Kanunun belirli hizmet amaçlı birlik anlayışıyla bağdaşmaz','Amaç ve hizmet kapsamı belirli olmalıdır.',['Her durumda kuruluşun tek şartıdır','Birliğe bakanlık yetkilerini otomatik verir','Bütün mahalli idareleri zorunlu üye yapar','Tüzük ve izin şartlarını kaldırır']],
 [3,'a','I. İmece emek katkısıyla ilişkilidir. II. Salma kanuni mali katkıdır. III. İmece ve salma köyün seçilmiş iki organıdır. Hangileri doğrudur?','I ve II','Araç ile organ farklıdır.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 ],trueFalse:[
 [1,'a','İmece ile salma aynı katkı türü değildir.','true','Emek ve mali katkı ayrılır.'],
 [2,'b','Kaymakamın bozma yetkisi muhtar yerine kendiliğinden yeni karar vermeyi de kapsar.','false','442 m.40 sınır koyar.'],
 [3,'c','Birlik kuruluş izni ile kurulmuş birliğe olağan üyelik işlemi aynı değildir.','true','Zorunlu katılma özel rejimi ayrıca.'],
 ],fillBlank:[
 [1,'a','Köy işinde birlikte emek verilmesi ___ olarak adlandırılır.','imece','Salma mali katkıdır.',['salma','kira','borçlanma']],
 [2,'b','Kaymakam köylü faydasına olmayan muhtar kararını bozabilir; yerine kendiliğinden karar ___.','veremez','Bozma ve yerine geçme farklı.',['vermek zorundadır','her halde verir','sınırsız verir']],
 [3,'c','Kurulmuş birliğe olağan üyelik başvurusunu ___ kabul eder.','birlik meclisi','İlgili mahalli idare meclisinin kararı da gerekir.',['BEDK','ilçe seçim kurulu','köy korucusu']],
 ],flashcard:[
 [1,'a','Kart: İki katkı','İmece: emek. Salma: kanuni mali katkı.','İkisi de organ adı değildir.'],
 [2,'b','Kart: Muhtarın iki işlevi','Köy idaresinin başı + kanundaki devlet işlerinin görevlisi.','Görevin niteliğini ayır.'],
 [3,'c','Kart: Birlik kuruluş/üyelik','Kuruluşta kesin tüzük ve Cumhurbaşkanı izni. Olağan sonradan üyelikte yerel meclis başvurusu ve birlik meclisi kabulü.','Özel zorunlu katılma ayrı.'],
 ],recall:[
 [1,'a','Köy derneği ile ihtiyar meclisi neden aynı organ değildir?','Dernek seçme hakkı olan köylülerin topluluğudur; ihtiyar meclisi farklı organdır.','Organı üyelik yapısıyla tanı.'],
 [2,'b','Muhtar kararı bozma yetkisinin yerine geçme sınırını söyle.','Kaymakam kararın yerine kendiliğinden yeni karar veremez.','m.40.'],
 [3,'c','Olağan birlik üyeliğinde Cumhurbaşkanı kuruluş izni yeniden aranır mı?','Hayır; ilgili yerel meclis kararı/başvurusu ve birlik meclisi kabulü yeterlidir.','Zorunlu katılma/ayrılma özel rejimi dışında.'],
 ],compass:[
 [1,'a','Köy ortak işinde işgücü katkısı planlanıyor. Hangi kavramı seçersin?','İmece','Mali salmadan ayır.',['Salma','Kira geliri','Kredi borcu','Taşınmaz satış bedeli']],
 [2,'b','Kaymakam muhtar kararını bozup yeni kararı kendisi yazmak istiyor. Hangi sınırı hatırlatırsın?','Bozma yetkisinin kendiliğinden yerine karar vermeyi kapsamadığını','Kanuni vesayet sınırı.',['Her bozmanın yeni karar zorunluluğu doğurduğunu','Köyün bütün yetkilerinin devredildiğini','Muhtarın her kararının yargı hükmü olduğunu','Köy tüzel kişiliğinin otomatik kalktığını']],
 [3,'c','Kurulmuş birliğe olağan katılım hazırlanıyor. Hangi usulü uygularsın?','Yerel meclis kararı/başvurusu ve birlik meclisi kabulü','Yeni kuruluş izni değildir.',['Yalnız bireysel sözlü başvuru','Her durumda yeni kuruluş kararnamesi','Yalnız kaymakamın şirket kaydı','Yalnız seçim kurulunun bütçe onayı']],
 ]});

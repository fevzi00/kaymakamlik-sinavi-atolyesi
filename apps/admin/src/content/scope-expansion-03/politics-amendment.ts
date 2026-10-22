import {pack,section} from './shared.ts';
const url='https://www.csgb.gov.tr/Media/smle4xok/t%C3%BCrkiye-cumhuriyeti-anayasas%C4%B1.pdf';
export const politicalSpec=pack('political','Anayasa Hukuku','Seçim, siyasi parti, kamu hizmeti ve vergi','Anayasa · siyasi haklar ve ödevler',url,{
 a:section('Anayasa m.67','Oy güvenceleri ve seçim değişikliklerini ayırır.','Seçimler serbest/eşit/gizli/genel/tek dereceli oy, açık sayım-döküm ve yargı denetimiyle yapılır. Seçme yaşı 18’dir. Seçim kanunu değişikliği yürürlüğünden itibaren bir yıl içinde yapılacak seçimlerde uygulanmaz.',url),
 b:section('Anayasa m.68, 70','Parti üyeliği ve kamu hizmetine giriş koşullarını ayırır.','Parti üyeliği için 18 yaş; kuruluşta ön izin yoktur. Memur statüsündeki kamu görevlileri ve yükseköğretim öncesi öğrenciler üyelik yasağı kapsamındadır. Kamu hizmetine almada görevin gerektirdiği nitelikler esas alınır.',url),
 c:section('Anayasa m.73','Mali güç, vergi kanuniliği ve sınırlı oran yetkisini tanır.','Vergi kamu giderleri için mali güce göre ödenir. Vergi/resim/harç ve benzeri yükümlülükler kanunla kurulur/değiştirilir/kaldırılır; kanuni sınırlar içinde belirli oran/istisna hükümlerinde Cumhurbaşkanına yetki verilebilir.',url),
}, {
 quiz:[
 [1,'a','Anayasal seçim ilkelerinde hangi eşleştirme doğrudur?','Gizli oy — açık sayım ve döküm','Oy gizliliği sayımın gizliliği değildir.',['Açık oy — gizli sayım','Gizli oy — gizli sayım','Açık oy — kapalı döküm','Yalnız dolaylı oy — yargı dışı denetim']],
 [1,'b','Anayasa’da siyasi parti üyeliği için yaş koşulu nedir?','18 yaşını doldurmak','m.68 koşuludur.',['16 yaş','20 yaş','21 yaş','25 yaş']],
 [1,'c','Vergi ödeme yükümlülüğünde anayasal ölçüt hangisidir?','Mali güç','m.73 kamu giderleriyle ilişkilidir.',['Yalnız oy sayısı','Yalnız meslek adı','Yalnız ikamet süresi','Yalnız parti üyeliği']],
 [2,'a','Seçim kanunu değişikliği yürürlüğe girdikten sekiz ay sonra seçim yapılacak. m.67’ye göre yeni hüküm bakımından sonuç nedir?','Bir yıllık süre dolmadığından bu seçimde uygulanmaz','Başlangıç yürürlük tarihidir.',['Her durumda hemen uygulanır','Süre yayım öncesinden hesaplanır','Yalnız oy sayısına göre uygulanır','Bir yıllık kural yalnız vergi içindir']],
 [2,'b','Kamu hizmetine girişte adaylar arasında hangi ölçüt anayasal olarak kullanılabilir?','Görevin gerektirdiği nitelikler','m.70 ilgisiz ayrımları dışlar.',['Adayın siyasi yakınlığı','Adayın soyadı','Adayın ailesinin unvanı','Adayın tercih ettiği parti']],
 [2,'b','m.68’e göre aşağıdakilerden hangisi siyasi parti üyeliği yasağı kapsamındadır?','Memur statüsündeki kamu görevlisi','Yükseköğretim öğrencisinin rejimi farklıdır.',['18 yaşını doldurmuş özel sektör çalışanı','18 yaşını doldurmuş yükseköğretim öğrencisi','18 yaşını doldurmuş serbest meslek sahibi','18 yaşını doldurmuş emekli vatandaş']],
 [2,'c','Cumhurbaşkanına vergi oranında değişiklik yetkisi verilmesi hangi çerçevede mümkündür?','Kanunun belirlediği aşağı-yukarı sınırlar içinde','Kanuniliği sınırsız idari yetkiye dönüştürmez.',['Kanunsuz ve sınırsız biçimde','Yalnız sözlü talimatla','Yalnız şirket sözleşmesiyle','Yalnız vergi yükümlüsünün tercihine göre']],
 [3,'a','I. Seçimler yargı denetimindedir. II. Sayım ve döküm açıktır. III. Oyların açıklığı anayasal kuraldır. Hangileri doğrudur?','I ve II','Gizli olan oy verme işlemidir.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 [3,'b','Siyasi partilerin ön izin olmadan kurulması neyi gerektirmez?','Anayasa ve kanun sınırlarından muaf olmalarını','Kuruluş serbestliği hukuki sınırsızlık değildir.',['Demokratik siyasi hayatla ilişkilerini','Kanuni faaliyet çerçevesini','Üyelik koşullarının incelenmesini','Kuruluş ve üyeliğin ayrı değerlendirilmesini']],
 [3,'c','Bir genelgeyle kanuni dayanak olmadan yeni vergi konuluyor. Öncelikle hangi ilkeye aykırılık vardır?','Verginin kanuniliği','Oran yetkisi ile yeni vergi kurma farklıdır.',['Seçimin tek dereceliliği','Parti üyeliği serbestliği','Toplantının silahsızlığı','Sendika üyeliği']],
 ],trueFalse:[
 [1,'a','Oy verme gizliliği ile açık sayım aynı seçimde birlikte bulunur.','true','m.67 güvenceleridir.'],
 [2,'b','Kamu hizmetine girişte siyasi yakınlık görevin niteliği yerine geçebilir.','false','m.70 ilgisiz ayrımı dışlar.'],
 [3,'c','Kanuni sınırlar içinde oran yetkisi, sınırsız yeni vergi koyma yetkisi değildir.','true','Kurma ile oran değişikliği ayrılır.'],
 ],fillBlank:[
 [1,'a','Anayasal seçimde oy gizli, sayım ve döküm ___tır.','açık','İki güvence birlikte uygulanır.',['gizli','yalnız sözlü','denetimsiz']],
 [2,'b','Kamu hizmetine almada görevin gerektirdiği ___ esas alınır.','nitelikler','m.70 ölçütüdür.',['siyasi yakınlık','aile unvanı','parti tercihi']],
 [3,'a','Seçim kanunu değişikliğinde uygulanmama dönemi yürürlükten itibaren ___ yıldır.','bir','m.67’de süre bir yıldır.',['iki','üç','beş']],
 ],flashcard:[
 [1,'a','Kart: Seçim güvenceleri','Gizli oy; açık sayım-döküm; yargı yönetim ve denetimi.','Birbirinin alternatifi değildir.'],
 [2,'b','Kart: Kamu hizmetine giriş','Görevin gerektirdiği nitelik dışındaki ayrım yapılamaz.','Adayın siyasi yakınlığı ölçüt değildir.'],
 [3,'c','Kart: Vergi yetkisi','Kanunilik; belirli hükümlerde kanuni sınırlar içindeki yetki.','Sınırsız genelge vergisi yoktur.'],
 ],recall:[
 [1,'a','Gizli oy ve açık sayımın neden çelişmediğini açıkla.','Biri seçmenin tercih gizliliğini, diğeri sonucun denetlenebilirliğini korur.','Farklı aşamalardır.'],
 [2,'b','Parti kurma serbestliği neden her faaliyetin serbest olduğu demek değildir?','Partiler Anayasa ve kanun çerçevesinde faaliyet yürütür.','Ön izin ile hukuki sınır ayrılır.'],
 [3,'c','Vergi koyma ile kanuni oran aralığında değişiklik yapmayı ayır.','Yeni yükümlülük kanunla kurulur; verilen sınırlı oran yetkisi bu yükümlülüğü değiştirebilir.','Yetki kaynağı kanundur.'],
 ],compass:[
 [1,'a','Seçim tutanağında sayımın gizli olacağı yazıyor. Hangi ilkeyi kontrol edersin?','Açık sayım ve döküm','Oy gizliliği sayım gizliliği değildir.',['Sadece seçilme yaşı','Yalnız vergi kanuniliği','Yalnız parti adı','Yalnız sendika kuruluşu']],
 [2,'b','Aday kamu görevi için siyasi görüşüyle eleniyor. Hangi ölçüte dönersin?','Görevin gerektirdiği nitelikler','m.70 ilgili ölçüttür.',['Ailenin geçmiş tercihi','Partinin oy oranı','Adayın soyadı','Seçim sandığı numarası']],
 [3,'c','Vergi genelgesinde yeni yükümlülük ile oran değişikliği karıştırılmış. Uygun kontrol nedir?','Kanuni dayanak ve yetkinin sınırlarını ayırmak','m.73 sınırsız yetki tanımaz.',['Yalnız genelge başlığını okumak','Her düzenlemeyi kanun saymak','Mali gücü tamamen dışlamak','Sözlü tercihi kanuna üstün tutmak']],
 ]});

export const amendmentSpec=pack('amendment','Anayasa Hukuku','Anayasa değişikliği ve halkoylaması','Anayasa m.175 · özgün nisap olayları',url,{
 a:section('Anayasa m.175/1; mevcut 600 üyeli Meclis hesabı','Teklif, görüşme ve kabul eşiklerini ayırır.','Yazılı teklif en az üye tamsayısının üçte biridir; Genel Kurulda iki görüşme ve kabul için beşte üç gizli oy gerekir. 600 üyede eşikler 200 ve 360’tır; toplantıya katılan sayı payda değildir.',url),
 b:section('Anayasa m.175/3–5','Geri gönderme ve halkoylama eşiklerini uygular.','360–399 aralığındaki kabulde iade edilmezse halkoylaması gerekir. En az 400 oyda doğrudan kabul veya iade sonrası aynen kabulün ilgili rejiminde halkoylaması mümkündür; zorunlu değildir. Geri gönderileni aynen kabul için üçte iki aranır.',url),
 c:section('Anayasa m.175/6–7','Geçerli halkoyu ve ayrı/birlikte oylama ölçütlerini tanır.','Halkoylamasında yürürlük için geçerli oyların yarısından çoğu kabul olmalıdır. TBMM değiştirilen hükümlerin hangilerinin birlikte veya ayrı oylanacağını kabul sırasında karara bağlar. Değiştirilemez hükümlerin ayrı yasağı saklıdır.',url),
}, {
 quiz:[
 [1,'a','600 üyeli TBMM’de anayasa değişikliği teklifinin asgari imza sayısı kaçtır?','200','600/3=200.',['120','180','300','360']],
 [1,'a','Anayasa değişikliği teklifi Genel Kurulda kaç defa görüşülür?','İki','m.175 iki görüşme öngörür.',['Bir','Üç','Dört','Beş']],
 [1,'a','Anayasa değişikliğinin kabulünde oylama usulü hangisidir?','Gizli oy','Kabul nisabı ve oylama usulü birlikte aranır.',['Açık oy','Yalnız işaret oyu','Yalnız sözlü onay','Komisyon başkanının tek oyu']],
 [2,'a','600 üyeli Mecliste anayasa değişikliği için asgari kabul oyu kaçtır?','360','Üye tamsayısının beşte üçüdür.',['200','301','330','400']],
 [2,'b','Anayasa değişikliği 380 oyla kabul edilmiş ve iade edilmemiştir. Hangi sonuç doğrudur?','Halkoyuna sunulmak üzere yayımlanır','360–399 aralığı zorunlu halkoylaması rejimindedir.',['Halkoylaması anayasal olarak yasaktır','Doğrudan kesin yürürlüğe girer','Kabul eşiği sağlanmadığından teklif yok sayılır','Yalnız komisyon kararıyla yürürlüğe girer']],
 [2,'b','İade edilen değişikliğin 600 üyeli Mecliste aynen kabulü için gereken oy sayısı nedir?','400','Üçte iki eşik uygulanır.',['200','300','360','399']],
 [2,'c','Halkoylamasında 1.000 geçerli oy verilmiştir. Kabul için asgari kabul oyu kaçtır?','501','Geçerli oyların yarısından çoğu gerekir.',['400','499','500','600']],
 [3,'b','Değişiklik doğrudan 420 oyla kabul edilmiştir. Halkoylaması bakımından hangi ifade doğrudur?','Cumhurbaşkanı kanunu veya gerekli gördüğü maddeleri halkoyuna sunabilir','En az üçte iki kabulde halkoylaması imkânı vardır.',['Her durumda halkoylaması yasaktır','Her durumda halkoylaması zorunludur','420 oy teklif için dahi yetersizdir','Halkoylamasını yalnız vali kararlaştırır']],
 [3,'a','Genel Kurula 480 üye katılmıştır. Değişiklik için kabul eşiği hangi sayıya göre hesaplanır?','600 üyelik tamsayıya göre 360','Katılım sayısı anayasal paydayı değiştirmez.',['480’in yarısına göre 240','480’in üçte birine göre 160','480’in beşte üçüne göre 288','Oturum başkanının tercihine göre']],
 [3,'c','Değiştirilen hükümlerin halkoyunda birlikte veya ayrı oylanması konusunda kim, hangi aşamada karar verir?','TBMM, değişikliği kabul sırasında','m.175/7 yetki ve aşamayı birlikte belirler.',['Vali, oy sayımı sırasında','Kaymakam, seçimden sonra','Şirket, yayımdan önce','Bakanlık, kesin sonuçtan sonra']],
 ],trueFalse:[
 [1,'a','Anayasa değişikliği kabul eşiği toplantıya katılanların çoğunluğuna göre hesaplanır.','false','Üye tamsayısı esas alınır.'],
 [2,'b','600 üyeli Mecliste 390 oy ve iade edilmeme hâli zorunlu halkoylaması rejimindedir.','true','Beşte üç ile üçte iki aralığıdır.'],
 [3,'c','Geçerli oyların tam yarısı değişikliğin halkoyunda kabulü için yeterlidir.','false','Yarısından çoğu gerekir.'],
 ],fillBlank:[
 [1,'a','600 üyede üçte bir teklif eşiği ___ imzadır.','200','600/3 hesabıdır.',['180','300','360']],
 [2,'b','600 üyede üçte iki kabul eşiği ___ oydur.','400','600×2/3 hesabıdır.',['300','360','399']],
 [3,'c','Halkoyunda kabul için geçerli oyların yarısından ___ gerekir.','çoğu','Tam yarı yeterli değildir.',['azı','tam yarısı','dörtte biri']],
 ],flashcard:[
 [1,'a','Kart: Üç temel usul','Üçte bir yazılı teklif; iki görüşme; beşte üç gizli kabul.','600 üyede 200/360.'],
 [2,'b','Kart: 360–399 ile 400+','İade edilmeyen ilk aralıkta zorunlu; 400+ rejiminde isteğe bağlı halkoylaması.','İade sonrası aynen kabul eşiği ayrıdır.'],
 [3,'c','Kart: Halkoyunun paydası','Geçerli oylar; kabul yarısından fazla.','Kayıtlı seçmen toplamı değildir.'],
 ],recall:[
 [1,'a','Anayasa teklif ve kabul eşiklerini neden aynı sayı sanmamalıyız?','Teklif üçte bir, kabul beşte üçtür.','Farklı aşamalardır.'],
 [2,'b','385 oyla kabul ve iade edilmemede sonraki zorunlu aşama nedir?','Halkoylamasına sunulmak üzere yayım.','Üçte ikinin altındaki kabul aralığıdır.'],
 [3,'c','2.000 geçerli oyda 1.000 kabul neden yetmez?','Geçerli oyların yarısından çoğu gerekir; asgari 1.001 kabul.','Eşitlik yeterli değildir.'],
 ],compass:[
 [1,'a','190 imzalı teklif, 600 üyeli Meclise sunulmuş. İlk hangi eksikliği tespit edersin?','200 imzalık teklif eşiği sağlanmamış','Kabul eşiği henüz sonraki aşamadır.',['400 oyla aynen kabul eksikliği','Halkoyunda 501 oy eksikliği','Oy sayımının tamamlanması','Sadece toplantı tarihinin eksikliği']],
 [2,'a','Katılan üye sayısıyla kabul nisabı hesaplanmış. Nasıl düzeltirsin?','Üye tamsayısı üzerinden beşte üç hesaplamak','m.175 paydayı belirler.',['Oylayanların yarısını almak','Başkanın oyunu çoğaltmak','Geçersiz oyları kabul saymak','Komisyon üye sayısını kullanmak']],
 [3,'b','420 oyla doğrudan kabulde “halkoylaması her durumda zorunlu” yazılmış. Düzeltme nedir?','Bu eşikte halkoylaması imkânı ile zorunluluğu ayırmak','Üçte iki ve üzeri ayrı rejimdir.',['420’yi yetersiz teklif saymak','Gizli oy koşulunu kaldırmak','Cumhurbaşkanının bütün yetkisini yok saymak','Katılımcı çoğunluğunu yeterli saymak']],
 ]});

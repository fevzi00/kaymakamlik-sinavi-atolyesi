import {pack,section,adminPdf} from './shared.ts';
const info='https://ayk.gov.tr/s12-mevzt/c56-standartlar/4982-sayl-bilgi-edinme-hakk-kanunu/';
const bedk='https://bedk.adalet.gov.tr/SayfaDetay/Hakkimizda';
const petition='https://gib.gov.tr/mevzuat/kanun/470/madde/9625';
export const petitionsSpec=pack('petitions','Demokratikleşme ve İnsan Hakları','Dilekçe, bilgi edinme ve BEDK başvuruları',adminPdf,info,{
 a:section('3071 m.4, 6, 7','Dilekçe hakkının temel usulünü ayırır.','Dilekçede ad-soyad, imza ve iş veya ikametgâh adresi bulunur. Belli bir konuyu içermeyen, yargı mercilerinin görevine giren veya zorunlu koşulları taşımayan dilekçeler incelenemez. Yetkili makama yapılan dilekçe için sonuç veya işlem safahatı hakkında en geç otuz gün içinde gerekçeli cevap verilir.',petition),
 b:section('PDF s.150–151; 4982 m.7, 9, 11','Mevcut belge, ayrılabilir gizlilik ve erişim süresini ayırır.','Kurumun elinde bulunan veya görevi gereği bulunması gereken bilgi istenir; yeni özel analiz oluşturma zorunluluğu yoktur. Gizli kısımlar ayrılabiliyorsa kalan kısım gerekçesi belirtilerek açıklanır. Genel erişim süresi 15 iş günüdür; kanundaki başka birim/görüş/birden çok kurum koşullarında 30 iş günüdür, gerekçe ilk 15 iş günü dolmadan yazılı bildirilir. Ücret bildirimi süreyi kesebilir.',info),
 c:section('PDF s.151; BEDK resmî usul açıklaması','İtiraz süresi ile karar süresini ayırır.','Ret kararının tebliğinden itibaren 15 gün içinde BEDK’ye itiraz edilebilir. Kurul 30 iş günü içinde karar verir. BEDK itirazı idari dava açma süresini durdurur. İtiraz süresindeki gün, iş günü diye değiştirilmez.',bedk),
},{quiz:[
 [1,'a','3071 sayılı Kanun bakımından yetkili makama yapılan dilekçeye sonuç veya işlem safahatı hakkında gerekçeli cevap verme üst süresi hangisidir?','30 gün','4982’nin iş günü süreleriyle karıştırılmaz.',['15 gün','15 iş günü','30 iş günü','60 iş günü']],
 [1,'b','4982 sayılı Kanun’da ücret bildirimi ve süre uzaması olmayan genel bilgiye erişim süresi hangisidir?','15 iş günü','Genel kural m.11’dedir.',['7 gün','15 gün','30 gün','30 iş günü']],
 [1,'c','Bilgi edinme isteminin reddine ilişkin tebliğden sonra BEDK itiraz süresi hangisidir?','15 gün','İş günü değildir.',['7 gün','15 iş günü','30 gün','30 iş günü']],
 [2,'a','Aşağıdakilerden hangisi 3071 uyarınca incelenemeyecek dilekçelerden biridir?','Belli bir konuyu içermeyen dilekçe','Kanunun m.6 ölçütüdür.',['Ad-soyad ve imza taşıyan dilekçe','İkametgâh adresi taşıyan dilekçe','Yetkili makama yöneltilen belirli bir talep','İş adresi bulunan belirli bir şikâyet']],
 [2,'b','İstenen belgenin açıklanması yasak kısmı kalanından ayrılabiliyor. 4982 uyarınca ne yapılır?','Yasak kısım çıkarılarak kalan kısım gerekçesi belirtilerek sunulur','Ayrılabilir kısmın erişimi korunur.',['Belgenin her kısmı gerekçesiz reddedilir','Yasak kısım da zorunlu olarak yayımlanır','Açık kısım yalnız mahkeme kararıyla sunulur','Belge bütün olarak yok edilir']],
 [2,'b','4982 uyarınca başka bir kurumun görüşüne ihtiyaç nedeniyle süre 30 iş gününe uzayacaksa bildirim ne zaman yapılır?','İlk 15 iş günlük süre dolmadan','Gerekçe ve uzama yazılı bildirilir.',['30 iş günü tamamlandıktan sonra','Yalnız ret davası açıldıktan sonra','Her durumda 60 gün dolunca','Yalnız ücret ödendikten sonra']],
 [2,'c','BEDK’nin itiraz hakkında karar verme süresi hangisidir?','30 iş günü','İtirazın 15 günlük süresinden ayrılır.',['7 gün','15 gün','15 iş günü','60 iş günü']],
 [3,'b','Başvurucu kurumda bulunmayan, görevi gereği de bulunması gerekmeyen yeni bir özel analiz raporu hazırlanmasını istemiştir. Hangisi doğrudur?','Kurum böyle bir özel analiz oluşturmayı gerektiren isteme olumsuz cevap verebilir','Bilgi edinme yeni araştırma hizmetiyle özdeş değildir.',['Her yeni analiz raporu hazırlanmak zorundadır','Başvurucunun istediği sonuç aynen rapora yazılmalıdır','Analiz mutlaka BEDK tarafından hazırlanır','Mevcut tüm belgeler de bu nedenle erişim dışına çıkar']],
 [3,'c','Usulüne uygun BEDK itirazının idari dava açma süresine etkisi hangisidir?','Süreyi durdurur','Süreyi bütünüyle ortadan kaldırmaz.',['Süreyi kesin olarak kaldırır','Süreyi her durumda sıfırdan başlatır','Süreyi etkilemez','Yargı yolunu sonsuza kadar kapatır']],
 [3,'a','I. Ad-soyad II. İmza III. İş veya ikametgâh adresi. 3071 m.4 bakımından hangileri dilekçede bulunmalıdır?','I, II ve III','İş veya ikametgâh adresi alternatif olarak düzenlenmiştir.',['Yalnız I','Yalnız II','I ve II','II ve III']],
 ],trueFalse:[
 [1,'b','4982’de genel erişim süresi 15 iş günüdür.','true','Ücret kesilmesi ve yasal uzama ayrı değerlendirilir.'],
 [2,'c','BEDK’ye tebliğden sonra itiraz için 15 iş günü vardır.','false','15 gün; iş günü değil.'],
 [3,'b','Ayrılabilen gizli kısım, belgenin açık kısmının da mutlaka gizlenmesini gerektirir.','false','Açık kısım ayrılarak sunulur.'],
 ],fillBlank:[
 [1,'a','3071’de gerekçeli cevap üst süresi ___ gündür.','30','Sonuç veya işlem safahatı bildirilir.',['7','15','60']],
 [2,'c','BEDK itirazı idari dava açma süresini ___.','durdurur','Yargı hakkını kaldırmaz.',['kaldırır','etkilemez','daima sıfırlar']],
 [3,'b','Bilgi erişiminin kanuni koşullarla 30 iş gününe uzaması ilk ___ iş günü dolmadan bildirilir.','15','Gerekçeli yazılı bildirim gereklidir.',['7','30','60']],
 ],flashcard:[
 [1,'a','Kart: Dilekçe cevap süresi','3071: en geç 30 gün içinde sonuç veya işlem safahatı hakkında gerekçeli cevap.','Takvim günü ile iş gününü ayır.'],
 [2,'b','Kart: Bilgi edinme süresi','4982: genel 15 iş günü; sayılı uzama koşullarında 30 iş günü ve zamanında gerekçeli yazılı bildirim.','Ücretin süreye etkisi ayrıca kontrol edilir.'],
 [3,'c','Kart: BEDK iki farklı süre','İtiraz: tebliğden 15 gün. Karar: 30 iş günü. İtiraz dava süresini durdurur.','Aynı tür gün değildir.'],
 ],recall:[
 [1,'a','Dilekçede adres için hangi alternatifler vardır?','İş veya ikametgâh adresi.','Ad-soyad ve imza da gerekir.'],
 [2,'b','Karma gizli/açık belgede hangi testi yaparsın?','Gizli kısmın açık kısımdan ayrılıp ayrılamadığını.','Ayrılabilir kısım erişime sunulur.'],
 [3,'c','15 gün ile 30 iş günü BEDK bakımından hangi iki aşamadır?','Ret tebliğinden itiraz süresi ve Kurulun karar verme süresi.','Başvuru ile karar süresini karıştırma.'],
 ],compass:[
 [1,'b','Yeni özel araştırma hazırlanması isteniyor. İlk kontrolün nedir?','Bilginin elde mevcut veya görev gereği mevcut olması gerekip gerekmediği','Bilgi edinmenin kapsamı belirlenir.',['Başvurucunun belirlediği sonucun doğruluğu','Mutlaka ücretli rapor yazılacağı','Her durumda ret kararının yasak olduğu','BEDK’nin doğrudan rapor yazacağı']],
 [2,'b','Bir belgenin sadece bir bölümü gizli. Hangi yaklaşımı seçersin?','Ayrılabilir açık kısmı sunmak','Kısmi erişim m.9 yaklaşımıdır.',['Belgenin her kısmını reddetmek','Gizli kısmı da zorunlu sunmak','Açık kısmı resen imha etmek','Belgeyi tümüyle yargı dışına taşımak']],
 [3,'c','BEDK itiraz süresini planlarken hangi birimi kullanırsın?','Tebliğden itibaren 15 gün','30 iş günü karar süresidir.',['Tebliğden itibaren 15 iş günü','Tebliğden itibaren 30 iş günü','Tebliğden itibaren 60 iş günü','Tebliğden itibaren 90 gün']],
 ]});

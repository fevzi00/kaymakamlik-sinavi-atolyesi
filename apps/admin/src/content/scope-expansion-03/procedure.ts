import {pack,section} from './shared.ts';
const law='https://mevzuat.adalet.gov.tr/mevzuat/103161';
const application='https://mevzuat.adalet.gov.tr/ictihat/1220802700';
const stay='https://www.danistay.gov.tr/assets/pdf/KararBultenleri/vddk/otuz-alti-sayili-karar-bulteni/2023-1174.pdf';
export const procedureSpec=pack('procedure','İdare Hukuku','İdari dava süreleri, başvuru ve yürütmenin durdurulması','2577 · genel usul kesiti',law,{
 a:section('2577 m.7; birincil yargı kararı','Genel süreyi özel sürelerden ayırır.','Özel kanunda ayrı süre bulunmadıkça Danıştay ve idare mahkemelerinde dava açma süresi 60 gündür. Vergi mahkemelerinde genel süre 30 gündür. Tebliğ, ilan ve uyuşmazlık türüne özgü başlangıçlar ayrıca kontrol edilir; her dava için aynı başlangıç varsayılmaz.',application),
 b:section('2577 m.11; birincil yargı kararı','İdari başvurunun süre etkisini uygular.','Dava süresi içinde işlemin kaldırılması, geri alınması, değiştirilmesi veya yeni işlem için üst makama; üst makam yoksa işlemi yapana başvuru süreyi durdurur. 30 gün cevap verilmezse ret sayılır. Ret veya zımni ret sonrası kalan süre işler; başvurudan önce geçen süre hesaba katılır. Özel kanuni rejimler ayrıca değerlendirilir.',application),
 c:section('2577 m.27 · genel kural ve istisna ayrımı','Yürütmenin durdurulmasını dava açılmasından ayırır.','Danıştay veya idare mahkemesinde dava açılması işlemi kendiliğinden durdurmaz. Genel yürütmeyi durdurma için açık hukuka aykırılık ile uygulanınca telafisi güç veya imkânsız zarar birlikte aranır. Vergi tahsilatı ve uygulanmakla etkisi tükenen işlem gibi özel düzenlemeler ayrı incelenir. YD kararına kanuni itiraz süresi tebliğden 7 gündür ve itiraz bir kez yapılır.',stay),
},{quiz:[
 [1,'a','Özel kanunda farklı süre yoksa idare mahkemesinde genel dava açma süresi kaç gündür?','60','m.7 genel kuralıdır.',['7','15','30','90']],
 [1,'a','Özel kanunda farklı süre yoksa vergi mahkemesinde genel dava açma süresi kaç gündür?','30','İdare mahkemesinin 60 gününden farklıdır.',['7','15','60','90']],
 [1,'c','Genel kural bakımından idare mahkemesinde dava açılması işlemin yürütülmesini nasıl etkiler?','Kendiliğinden durdurmaz','Vergi davalarının özel tahsilat kuralı bu kökün dışındadır.',['Her durumda kendiliğinden durdurur','İşlemi kesin olarak kaldırır','İşlemi otomatik olarak geri alır','İşlemi yeni işlemle değiştirir']],
 [2,'b','m.11 kapsamındaki idari başvuru hangi makama yapılır?','Üst makama; yoksa işlemi yapan makama','Genel başvuru mercii budur.',['Yalnız ilk derece mahkemesine','Yalnız işlemden yararlanan kişiye','Her durumda BEDK’ye','Her durumda TBMM Başkanlığına']],
 [2,'b','m.11 başvurusuna kaç gün cevap verilmemesi ret sayılır?','30','Eski 60 gün bilgisi kullanılmaz.',['7','15','60','90']],
 [2,'c','Genel yürütmeyi durdurma koşullarını hangi seçenek birlikte verir?','Açık hukuka aykırılık ve telafisi güç veya imkânsız zarar','İki koşul birlikte gerekir.',['Yalnız dava dilekçesi verilmesi','Yalnız işlemin başvurucuya yarar sağlamaması','Yalnız idarenin savunma sunması','Yalnız dava süresinin uzun olması']],
 [2,'c','2577’de yürütmeyi durdurma kararına kanuni itiraz süresi tebliğden kaç gündür?','7','Esasa ilişkin genel dava süresi değildir.',['15','30','60','90']],
 [3,'b','Özel rejimi olmayan 60 günlük dava süresinin 18 günü geçtikten sonra usulüne uygun m.11 başvurusu yapılmış ve açık ret tebliğ edilmiştir. Önceden geçen süre dikkate alındığında kalan kaç gündür?','42','60−18; başvuru önceki süreyi silmez.',['18','30','60','78']],
 [3,'c','I. Açık hukuka aykırılık gerekir. II. Telafisi güç veya imkânsız zarar gerekir. III. Genel kuralda koşullardan yalnız biri yeterlidir. Hangileri doğrudur?','I ve II','Birlikte aranan koşullardır.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 [3,'b','Özel rejimi olmayan m.11 başvurusundan sonra ret üzerine süre hesabında hangi yaklaşım doğrudur?','Başvurudan önceki süreyi sayıp kalan süreyi işletmek','Genel kural tam yeni süre değildir.',['Önceden geçen bütün süreyi yok saymak','Her durumda yeni 90 gün vermek','Dava hakkını otomatik düşmüş saymak','İdari başvuruyu süresiz koruma saymak']],
 ],trueFalse:[
 [1,'c','Genel idari dava açılması tek başına işlemin yürütülmesini durdurmaz.','true','Özel rejimler ayrıca incelenir.'],
 [2,'b','m.11 başvurusu genel kuralda geçmiş dava süresini tamamen sıfırlar.','false','Süre durur; kalan işler.'],
 [3,'c','Genel YD değerlendirmesinde açık hukuka aykırılık ile zarar koşulu birlikte aranır.','true','Tek koşul yeterli değildir.'],
 ],fillBlank:[
 [1,'a','Özel süre yoksa Danıştay’da genel dava açma süresi ___ gündür.','60','Vergi mahkemesi genel süresi 30 gündür.',['7','15','30']],
 [2,'b','m.11 başvurusunda 30 gün cevap verilmezse istek ___ sayılır.','reddedilmiş','Zımni ret kuralıdır.',['kabul edilmiş','geri alınmış','yargıda iptal edilmiş']],
 [3,'b','60 günlük genel sürede 24 gün geçtikten sonra duran süre ret sonrasında kalan ___ günle devam eder.','36','60−24.',['24','60','84']],
 ],flashcard:[
 [1,'a','Kart: Genel dava süreleri','Danıştay/idare: 60 gün. Vergi: 30 gün. Özel kanun süreleri ayrı.','Başlangıcı ayrıca belirle.'],
 [2,'b','Kart: m.11 etkisi','Süresinde başvuru durdurur; 30 gün cevapsızlık ret. Retten sonra kalan süre işler.','Özel rejimi kontrol et.'],
 [3,'c','Kart: YD testi','Açık hukuka aykırılık + telafisi güç/imkânsız zarar.','Dava açmakla otomatik YD olmaz.'],
 ],recall:[
 [1,'c','YD kararına itirazın kanuni süresini hatırla.','Tebliğden 7 gün; itiraz bir kez yapılır.','Esas dava süresinden farklı.'],
 [2,'b','60 günlük genel sürenin 11 günü geçmişken m.11 ile duran sürede ret sonrası kaç gün kalır?','49 gün.','Önceden geçen 11 günü say.'],
 [3,'c','Vergi tahsilatına ilişkin özel dava etkisini tüm idari davalara neden uygulayamazsın?','m.27’de vergiye özgü hükümler vardır; genel idari dava kendiliğinden durdurmaz.','Genel ve özel rejimleri ayır.'],
 ],compass:[
 [1,'a','İdari dava için takvim oluşturuyorsun. İlk kontrolün nedir?','Uyuşmazlıkta özel süre ve başlangıç kuralı bulunup bulunmadığı','60 gün varsayımını koşullandır.',['Her davada otomatik 60 gün kabulü','Her davada otomatik 30 gün kabulü','Her davada otomatik YD kabulü','Her başvuruyu dava süresi dışında sayma']],
 [2,'c','İşlemin yürütülmesini durdurmak istiyorsun. Genel koşul testinde neyi birlikte değerlendirirsin?','Açık hukuka aykırılık ve telafisi güç veya imkânsız zararı','İki koşul birlikte aranır.',['Yalnız başvurucunun isteğini','Yalnız dilekçenin sayfa sayısını','Yalnız idarenin cevabını','Yalnız davanın açılmış olmasını']],
 [3,'b','m.11 ret cevabı geldi; geçmiş 25 günü olan 60 günlük genel süre için ne yaparsın?','Kalan 35 günü esas alırsın','Süre durur, sıfırlanmaz.',['Yeni 60 gün başlatırsın','Yeni 90 gün başlatırsın','Süreyi tamamen kalkmış sayarsın','Geçen süreyi ikinci kez ekleyip 85 gün sayarsın']],
 ]});

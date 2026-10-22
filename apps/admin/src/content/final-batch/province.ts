import {finalPack,section} from './shared.ts';
const url='https://develi.meb.gov.tr/meb_iys_dosyalar/2024_01/12192631_5442ilidaresikanunu.pdf';
export const provinceDetailSpec=finalPack('province-detail','Türkiye’nin İdari Yapısı','Mülki sınır, kuruluş ve valinin genel emirleri','5442 m.2,3,4,9 · seçilmiş hükümler',url,{
 a:section('5442 m.2/A–B','Kuruluş değişikliği ile sınır değişikliğinin işlem türünü ayırır.','İl ve ilçe kurulması/kaldırılması, merkezlerinin belirtilmesi, adlarının değiştirilmesi ve bir ilçenin başka ile bağlanması kanunladır. İl/ilçe sınır değişikliği ve köy/kasabanın başka il veya ilçeye bağlanması Cumhurbaşkanı onayıyla olur. Bu kesit bucakların fiili varlığına veya güncel atama koşullarına ilişkin iddia içermez.',url),
 b:section('5442 m.3,4,9','Yetki genişliğini ayrı yerel kişilikten ve sınırsız norm koymadan ayırır.','İllerin idaresi yetki genişliğine dayanır. İl genel idaresinin başı validir; vali ilde Cumhurbaşkanının temsilcisi ve idari yürütme vasıtasıdır. Genel emirler mevzuatın verdiği yetki ve yüklediği ödevler için çıkarılıp ilan edilir. m.4’te adli ve askeri kuruluşlar bakımından istisnalar vardır; her kuruluşu istisnasız aynı hiyerarşiye sokmak yanlıştır.',url),
},{quiz:[
 [1,'a','Yeni bir ilçe kurulması için 5442 m.2/A’da öngörülen işlem hangisidir?','Kanun','Kuruluş işlemi sınır düzenlemesiyle aynı değildir.',['Valinin genel emri','Belediye tarifesi','Kaymakamın talimatı','Cumhurbaşkanı onayı']],
 [1,'a','Mevcut bir ilçenin adının değiştirilmesi hangi işlem türünü gerektirir?','Kanun','İlçe adı m.2/A kapsamındadır.',['Muhtar kararı','Vali genel emri','Belediye encümeni kararı','Bakanlık iç yazışması']],
 [1,'b','5442’ye göre il genel idaresinin başı ve mercii kimdir?','Vali','m.4 merkezi taşra idaresini düzenler.',['İl genel meclisi başkanı','Belediye başkanı','Danıştay başkanı','Birlik encümeni başkanı']],
 [2,'a','Bir köyün başka ilçeye bağlanması ile bir ilçenin başka ile bağlanması hangi sırayla yapılır?','Cumhurbaşkanı onayı — kanun','Köy bağlılığı m.2/B, ilçenin başka ile bağlanması m.2/A kapsamındadır.',['Kanun — Cumhurbaşkanı onayı','Vali emri — kaymakam emri','Belediye kararı — muhtar kararı','İl encümeni — birlik meclisi']],
 [2,'a','İlçe sınırı değiştirilmekte; ilçe kurulması veya kaldırılması söz konusu olmamaktadır. Hangi işlem aranır?','Cumhurbaşkanı onayı','Sınır işlemi m.2/B’dedir.',['Mutlaka anayasa değişikliği','Yalnız belediye referandumu','Yalnız muhtar kararı','Yalnız kaymakam iç emri']],
 [2,'b','Valinin genel emir çıkarma yetkisi hangi çerçevede değerlendirilir?','Mevzuatın verdiği yetki ve yüklediği ödevler içinde','m.9 genel emir yetkisini dayanağa bağlar.',['Kanunu değiştirme yetkisi olarak','Yargı kararını kaldırma yetkisi olarak','Bütün anayasal hakları koşulsuz durdurma olarak','Mevzuattan bağımsız yerel yasama olarak']],
 [3,'b','Yetki genişliği esasına dayanılması aşağıdaki sonuçlardan hangisini tek başına doğurmaz?','İl genel idaresinin devletten ayrı yerel kamu kişiliği kazanmasını','Merkezi taşrada karar yetkisi ile ayrı tüzel kişilik farklıdır.',['Merkezi taşra idaresinde yetki kullanımını','Valinin il genel idaresinde baş olmasını','Hizmetlerin taşra düzeyinde yürütülmesini','Kanuni çerçevenin korunmasını']],
 [3,'a','I. İl kaldırılması kanunladır. II. İl sınırı değişikliği Cumhurbaşkanı onayıyladır. III. Her iki işlem yalnız vali emriyle yapılır. Hangileri doğrudur?','I ve II','Kuruluş ve sınır işlemlerinin dayanakları ayrıdır.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 [3,'b','İldeki bütün adli ve askeri kuruluşların hiçbir istisna olmadan m.4 uyarınca valinin emrinde olduğu savı neden yanlıştır?','Maddede bu kuruluşlar için istisnalar bulunmaktadır.','Genel idare hiyerarşisini istisnasız bütün örgütlere yayma.',['Valinin hiçbir merkezi idare görevi yoktur.','İlde bütün görevleri yalnız belediye yapar.','Bütün adli kuruluşlar meslek odasıdır.','Mülki sınırlar yalnız siyasi parti kararına dayanır.']],
 ],trueFalse:[
 [1,'a','İl merkezinin belirtilmesi 5442 m.2/A uyarınca kanunla yapılır.','true','Kuruluş ve merkez işlemi m.2/A’dadır.'],
 [2,'a','Bir ilçenin başka ile bağlanması, ilçe sınırı değişikliği gibi yalnız Cumhurbaşkanı onayıyla yapılır.','false','İlçenin başka ile bağlanması kanun gerektirir.'],
 [3,'b','Genel emir yetkisi, mevzuata aykırı yeni bir yerel kanun çıkarma yetkisi değildir.','true','Yetkinin kaynağı ve sınırı mevzuattır.'],
 ],fillBlank:[
 [1,'b','İllerin idaresi ___ esasına dayanır.','yetki genişliği','5442 m.3 merkezi taşra ilkesidir.',['yerel egemenlik','özel hukuk ortaklığı','belediye vesayeti']],
 [2,'a','İl ve ilçelerin sınırlarının değiştirilmesi m.2/B’ye göre ___ ile yapılır.','Cumhurbaşkanı onayı','Yeni il veya ilçe kuruluşunu bu kuralla karıştırma.',['muhtar talimatı','belediye bütçesi','kaymakam genelgesi']],
 [3,'b','Vali genel emirleri mevzuatın verdiği yetkiyi kullanmak için çıkarır ve bunları ___.','ilan eder','m.9/Ç genel emrin ilanını da öngörür.',['yalnız kendi özel defterinde tutar','kanun yerine kabul eder','mahkeme hükmü sayar']],
 ],flashcard:[
 [1,'a','Mülki işlem kartı: kuruluş ile sınır','İl/ilçe kuruluşu kanun; sınır değişikliği Cumhurbaşkanı onayı','Her ikisine tek işlem türü atama.'],
 [2,'a','Bağlılık kartı: köy ve ilçe','Köyün başka ilçeye bağlanması onay; ilçenin başka ile bağlanması kanun','İdari birimin türü sonuca etki eder.'],
 [3,'b','Genel emir kartı: hukuki sınır','Mevzuata dayalı yetki ve ödevin uygulanması; kanunu değiştiren bağımsız yasama değildir.','Hak sınırlamalarında ayrıca kanuni ve anayasal koşullar korunur.'],
 ],recall:[
 [1,'b','Valinin Cumhurbaşkanıyla ildeki anayasal-idari ilişkisini hatırla.','Cumhurbaşkanının temsilcisi ve idari yürütme vasıtasıdır.','5442 m.9.'],
 [2,'a','Bir ilçenin adı ve sınırı değiştirilecekse iki işlem türünü sırayla hatırla.','Ad için kanun; sınır için Cumhurbaşkanı onayı','m.2/A–B ayrımı.'],
 [3,'b','Yetki genişliğiyle yerinden yönetimin hukuki kişilik bakımından farkını açıkla.','Yetki genişliği merkezi idare içindedir; ayrı yerel kişilik doğurması gerekmez.','İl genel idaresini il özel idaresiyle özdeşleştirme.'],
 ],compass:[
 [1,'a','Dosya yalnız yeni il kurulmasına ilişkindir. Hangi işlem yolunu seçersin?','Kanuni kuruluş yolunu','m.2/A.',['Valinin ilanını tek başına yeterli sayarım','Muhtar kararıyla sonuçlandırırım','Belediye gelir tarifesine eklerim','Birlik encümeninin kararına bırakırım']],
 [2,'a','Dosyada köyün başka ilçeye bağlanması, ilçe kurulması gibi yazılmıştır. Ne yaparsın?','Birimin türünü ayırıp m.2/B onay yolunu incelerim','Köy bağlılığı ile ilçe kuruluşu farklıdır.',['Her bağlılığı anayasa değişikliğine dönüştürürüm','Her iki dosyayı yalnız muhtara gönderirim','Kanun ile genel emri aynı sayarım','Sınır değişikliğinde hukuki dayanak aramam']],
 [3,'b','Vali genel emriyle kanuni bir koşulun kaldırıldığı ileri sürülüyor. İlk hukuki inceleme hangisi olmalı?','Emrin yetki dayanağını ve üst normlarla uyumunu denetlemek','Genel emir sınırsız düzenleme yetkisi değildir.',['Emrin başlığına bakıp her durumda geçerli saymak','Kanunun il sınırında uygulanmadığını varsaymak','İlanı anayasa değişikliği saymak','İdari emri kesin ceza hükmüne dönüştürmek']],
 ]});

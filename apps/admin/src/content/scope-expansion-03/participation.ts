import {pack,section} from './shared.ts';
const url='https://www.coe.int/en/web/participatory-democracy/about-participatory-democracy';
const matrix='https://rm.coe.int/16802eede1';
export const participationSpec=pack('participation','Demokratikleşme ve İnsan Hakları','Katılımcı demokrasi ve karar süreçleri','Avrupa Konseyi · katılımcı demokrasi',url,{
 a:section('Katılımcı demokrasi · kavramsal çerçeve','Seçim dışındaki katılımı tanır.','Katılımcı süreçler yurttaşların ve sivil toplumun kendilerini etkileyen kararlara katkısını destekler. Katılım seçim gününe indirgenmez; bilgiye erişim, görüş bildirme ve ortak çalışma gibi farklı düzeyler vardır.',url),
 b:section('Sivil katılım matrisi · düzeyler','Bilgilendirme, danışma, diyalog ve ortaklığı ayırır.','Bilgilendirme belge ve veriye erişim sağlar. Danışma görüş ve geri bildirim ister. Diyalog karşılıklı, süreklilik taşıyan tartışmayı; ortaklık birlikte hazırlama ve ortak çalışma gibi daha yoğun katılımı ifade eder. Bu kavramsal sınıflama her ülkede aynı yasal yetkiyi doğurmaz.',matrix),
 c:section('Sivil katılım matrisi · politika döngüsü','Karar öncesi ve sonrası katılımı ayırır.','Gündem belirleme, taslak hazırlama, karar, uygulama, izleme ve yeniden düzenleme süreçlerinde katılım araçları kullanılabilir. Bir taslağa görüş alma ile uygulanmış politikanın sonuçlarını izleme farklı aşamalardır. Katılımcı bütçe ve yurttaş meclisi örnek araçlardır; tek zorunlu model değildir.',matrix),
},{quiz:[
 [1,'a','Katılımcı demokrasi bakımından aşağıdakilerden hangisi doğrudur?','Yurttaşların karar süreçlerine katkısı seçim dışındaki araçlarla da sağlanabilir','Katılım yalnız oy verme değildir.',['Katılım yalnız seçim gününde mümkündür','Seçim dışı görüş bildirme katılım sayılmaz','Sivil toplumun karar süreçlerinde rolü bulunamaz','Katılım yalnız kamu personeline açıktır']],
 [1,'b','Bir idare politika taslağını erişime açmış, henüz görüş toplamamıştır. Bu işlem en doğrudan hangi düzeye örnektir?','Bilgilendirme','Belgeye erişim, danışmadan ayrılır.',['Danışma','Diyalog','Ortaklık','Ortak karar alma']],
 [1,'c','Uygulanmış bir programın sonuçlarının yurttaşlarla değerlendirilmesi hangi aşamaya örnektir?','İzleme','Karar sonrası sonuçlar incelenir.',['Gündem belirleme','Taslak hazırlama','İlk kararın alınması','Taslağın ilk ilanı']],
 [2,'b','İdarenin bir düzenleme taslağı hakkında yazılı görüş istemesi en doğrudan hangi katılım düzeyidir?','Danışma','Görüş toplamak, yalnız bilgi vermekten ileridir.',['Bilgilendirme','Yalnız duyuru','Yalnız arşivleme','Ortak kararın zorunlu devri']],
 [2,'b','İdare ile sivil toplumun düzenli karşılıklı toplantılarla politika seçeneklerini tartışması hangi kavrama en yakındır?','Diyalog','Karşılıklı süreklilik ayırt edicidir.',['Tek yönlü bilgilendirme','Belgesiz ilan','Yalnız veri depolama','Seçim sandığının kurulması']],
 [2,'c','Bir sorunun kamu politikası gündemine alınması için yurttaşların öneri sunması hangi aşamayla ilişkilidir?','Gündem belirleme','Henüz taslak veya uygulama aşaması değildir.',['Kesinleşmiş kararın icrası','Uygulama sonrası denetim','Sonuç raporunun arşivlenmesi','Tamamlanmış programın kapanışı']],
 [2,'b','Kamu görevlileri ile sivil toplum temsilcilerinin taslağı birlikte hazırladığı çalışma grubu hangi düzeye en yakındır?','Ortaklık','Birlikte hazırlama, sıradan görüş almadan ayrılır.',['Tek yönlü bilgi aktarımı','Yalnız taslak duyurusu','Yalnız belge talebi','Yalnız kamuoyu araştırması']],
 [3,'c','I. Katılım gündem belirlemede kullanılabilir. II. Uygulamanın izlenmesinde kullanılabilir. III. Yalnız nihai karar anında kullanılabilir. Hangileri doğrudur?','I ve II','Politika döngüsü yalnız karar anından oluşmaz.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 [3,'b','Sivil katılım matrisindeki ortaklık kavramından aşağıdaki sonuçlardan hangisi doğrudan çıkarılamaz?','Her ülkede tüm nihai karar yetkisinin sivil topluma devredildiği','Kavramsal düzey tek başına hukuki yetki devri değildir.',['Birlikte taslak hazırlanabileceği','Ortak çalışma grubunun kullanılabileceği','Katılım yoğunluğunun artabileceği','İdare ve sivil toplumun birlikte çalışabileceği']],
 [3,'c','Bir idare önce taslağa görüş almış, sonra uygulamanın etkilerine ilişkin geri bildirim toplamıştır. Bu iki işlem hangi sırayla ayrılır?','Taslak hazırlama sürecine katkı → uygulama sonuçlarının izlenmesi','İşlemlerin politika döngüsündeki yeri farklıdır.',['İzleme → ilk gündem belirleme','Uygulama → taslaktan önceki ilan','Nihai karar → yalnız seçim hazırlığı','Gündem belirleme → taslağın ilk yazımı']],
 ],trueFalse:[
 [1,'a','Yurttaşların yerel politika hakkında görüş sunması seçim dışında da katılım olabilir.','true','Karar süreçlerine katkı esas alınır.'],
 [2,'b','Taslağı sadece yayımlamak ile taslağa görüş istemek aynı katılım işlemidir.','false','Bilgilendirme ile danışma farklıdır.'],
 [3,'c','Katılım araçları yalnız karar öncesinde değil, uygulamanın izlenmesinde de kullanılabilir.','true','Döngünün farklı aşamalarına yayılır.'],
 ],fillBlank:[
 [1,'b','Politika belgelerine tek yönlü erişim sağlama en doğrudan ___ düzeyidir.','bilgilendirme','Henüz karşılıklı görüş toplama yoktur.',['danışma','diyalog','ortaklık']],
 [2,'b','Taslak hakkında yurttaş görüşlerinin istenmesi ___ düzeyine örnektir.','danışma','Geri bildirim talep edilir.',['yalnız bilgilendirme','yalnız arşivleme','zorunlu yetki devri']],
 [3,'c','Uygulanmış bir politikanın sonuçlarına ilişkin geri bildirim ___ aşamasına katkı sağlar.','izleme','Karar sonrasında etkiler değerlendirilir.',['ilk gündem belirleme','ilk taslak yazımı','seçmen kütüğü oluşturma']],
 ],flashcard:[
 [1,'a','Kart: Katılımın kapsamı','Oy vermenin yanında karar süreçlerine görüş ve katkı sunma yolları da vardır.','Tek araç varsayma.'],
 [2,'b','Kart: Dört katılım düzeyi','Bilgilendirme, danışma, diyalog ve ortaklık.','Bunlar kavramsal düzeylerdir; aynı hukuki yetki değildir.'],
 [3,'c','Kart: Politika döngüsü','Gündem → taslak → karar → uygulama → izleme → yeniden düzenleme.','Katılım farklı aşamalarda mümkündür.'],
 ],recall:[
 [1,'b','Belge yayımlamakla görüş istemeyi hangi iki düzeyle ayırırsın?','Bilgilendirme ve danışma.','Erişim ile geri bildirim ayrılır.'],
 [2,'b','Düzenli karşılıklı tartışma ile birlikte taslak hazırlama hangi düzeylere örnektir?','Diyalog ve ortaklık.','Yoğunluk ve çalışma şekli farklıdır.'],
 [3,'c','Katılımcı bütçeyi tek zorunlu model saymak neden yanlıştır?','Katılımın farklı düzey ve araçları vardır; örnek araç tek zorunlu hukuki model değildir.','Örnek ile zorunluluğu ayır.'],
 ],compass:[
 [1,'b','Bir taslak erişime açılacak; henüz görüş istenmiyor. İşlemi nasıl sınıflandırırsın?','Bilgilendirme olarak','Tek yönlü erişimdir.',['Danışma olarak','Ortak hazırlama olarak','Ortak nihai karar olarak','Diyalog toplantısı olarak']],
 [2,'c','Program uygulanmış; kullanıcıların sonuç değerlendirmesini topluyorsun. Hangi aşamayı seçersin?','İzleme','Etki geri bildirimi karar sonrasındadır.',['İlk gündem belirleme','İlk taslak yazma','Seçmen listesini düzenleme','Henüz karar konusunu seçme']],
 [3,'b','Birlikte çalışma grubuna ortaklık adı verilmiş. Yetki bakımından hangi kontrolü yaparsın?','Grubun hukuki yetkisini ayrıca incelemek','Katılım adı otomatik yetki devri doğurmaz.',['Bütün karar yetkisini devredilmiş saymak','Yargısal yetkiyi gruba geçmiş saymak','Bütün üyeleri seçilmiş kamu organı saymak','İdarenin bütün sorumluluğunu kalkmış saymak']],
 ]});

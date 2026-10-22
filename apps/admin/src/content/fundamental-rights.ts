import { emptyWorkspace, validateWorkspace } from '../editorial.ts';
import type { Draft } from '../editorial.ts';
import { productionModes } from '../productionTypes.ts';
import type { ProductionMode } from '../productionTypes.ts';
import type { Row } from './constitution-set-01.ts';
export const rightsPackageId = 'constitution-rights-20261009-01';
export const rightsSource = `MADDE 12- Herkes, kişiliğine bağlı, dokunulmaz, devredilmez, vazgeçilmez temel hak ve hürriyetlere sahiptir.
Temel hak ve hürriyetler, kişinin topluma, ailesine ve diğer kişilere karşı ödev ve sorumluluklarını da ihtiva eder.
MADDE 13- Temel hak ve hürriyetler, özlerine dokunulmaksızın yalnızca Anayasanın ilgili maddelerinde belirtilen sebeplere bağlı olarak ve ancak kanunla sınırlanabilir. Bu sınırlamalar, Anayasanın sözüne ve ruhuna, demokratik toplum düzeninin ve lâik Cumhuriyetin gereklerine ve ölçülülük ilkesine aykırı olamaz.
MADDE 14- Anayasada yer alan hak ve hürriyetlerden hiçbiri, Devletin ülkesi ve milletiyle bölünmez bütünlüğünü bozmayı ve insan haklarına dayanan demokratik ve lâik Cumhuriyeti ortadan kaldırmayı amaçlayan faaliyetler biçiminde kullanılamaz.
Anayasa hükümlerinden hiçbiri, Devlete veya kişilere, Anayasayla tanınan temel hak ve hürriyetlerin yok edilmesini veya Anayasada belirtilenden daha geniş şekilde sınırlandırılmasını amaçlayan bir faaliyette bulunmayı mümkün kılacak şekilde yorumlanamaz.
Bu hükümlere aykırı faaliyette bulunanlar hakkında uygulanacak müeyyideler, kanunla düzenlenir.
MADDE 15- Savaş, seferberlik veya olağanüstü hallerde, milletlerarası hukuktan doğan yükümlülükler ihlal edilmemek kaydıyla, durumun gerektirdiği ölçüde temel hak ve hürriyetlerin kullanılması kısmen veya tamamen durdurulabilir veya bunlar için Anayasada öngörülen güvencelere aykırı tedbirler alınabilir.
Birinci fıkrada belirlenen durumlarda da, savaş hukukuna uygun fiiller sonucu meydana gelen ölümler dışında, kişinin yaşama hakkına, maddi ve manevi varlığının bütünlüğüne dokunulamaz; kimse din, vicdan, düşünce ve kanaatlerini açıklamaya zorlanamaz ve bunlardan dolayı suçlanamaz; suç ve cezalar geçmişe yürütülemez; suçluluğu mahkeme kararı ile saptanıncaya kadar kimse suçlu sayılamaz.
MADDE 16- Temel hak ve hürriyetler, yabancılar için, milletlerarası hukuka uygun olarak kanunla sınırlanabilir.`;
const objectives: Record<string, string> = {
 '12': 'Hakların niteliğini ve ödev-sorumluluk boyutunu ayırt eder.',
 '13': 'Olağan sınırlamanın kanun, sebep, öz ve ölçülülük güvencelerini tanır.',
 '14': 'Kötüye kullanma yasağını ve devlete/kişilere yönelik yorum sınırını ayırt eder.',
 '15': 'Durdurma şartlarını, ölçüsünü ve korunan güvenceleri ayırt eder.',
 '16': 'Yabancılar bakımından sınırlamanın biçim ve uygunluk koşullarını tanır.',
};
const rows: Record<ProductionMode, Row[]> = {
 quiz: [
  [1,'12','1982 Anayasası’na göre temel hak ve hürriyetlerin niteliğiyle ilgili aşağıdaki ifadelerden hangisi yanlıştır?','Temel hak ve hürriyetler kişinin iradesiyle devredilebilir.','12. madde temel hak ve hürriyetleri devredilmez olarak nitelendirir. Kişiye bağlılık, dokunulmazlık ve vazgeçilmezlik de aynı maddede düzenlenmiştir.',['Herkes temel hak ve hürriyetlere sahiptir.','Temel hak ve hürriyetler kişiliğe bağlıdır.','Temel hak ve hürriyetler dokunulmazdır.','Temel hak ve hürriyetler vazgeçilmezdir.']],
  [2,'13','I. Hakkın özüne dokunulmaması\nII. Sınırlamanın kanunla yapılması\nIII. Ölçülülük ilkesine uygunluk\n1982 Anayasası’nın 13. maddesine göre temel hak ve hürriyetlerin sınırlanmasında yukarıdakilerden hangileri aranır?','I, II ve III','13. madde her üç güvenceyi de içerir. Bunlar maddede düzenlenen güvencelerin tamamı değil, soruda verilen üç unsurudur.',['Yalnız I','Yalnız II','I ve II','II ve III']],
  [2,'14','1982 Anayasası’na göre temel hak ve hürriyetlerin kötüye kullanılması yasağına aykırı faaliyetlere uygulanacak müeyyideler aşağıdakilerden hangisiyle düzenlenir?','Kanunla','14. maddenin son fıkrası müeyyidelerin kanunla düzenleneceğini belirtir. Diğer düzenleme türleri bu açık hükmün yerine geçmez.',['Cumhurbaşkanlığı kararnamesiyle','Cumhurbaşkanı kararıyla','Bakanlık yönetmeliğiyle','Türkiye Büyük Millet Meclisi İçtüzüğü ile']],
  [2,'15','1982 Anayasası’na göre olağanüstü hâllerde temel hak ve hürriyetlerin kullanılmasının durdurulmasıyla ilgili aşağıdaki ifadelerden hangisi doğrudur?','Milletlerarası hukuktan doğan yükümlülükler ihlal edilmemelidir.','15. madde durdurma ve tedbir rejimini milletlerarası yükümlülüklere ve durumun gerektirdiği ölçüye bağlar. Olağanüstü hâl sınırsız yetki doğurmaz.',['Bütün anayasal güvenceler istisnasız ortadan kalkar.','Tedbirlerin durumun gerektirdiği ölçüde olması aranmaz.','Suçluluğun mahkeme kararıyla saptanması güvencesi kaldırılabilir.','Suç ve cezaların geçmişe yürütülmesi serbesttir.']],
  [1,'16','1982 Anayasası’na göre yabancıların temel hak ve hürriyetleri aşağıdakilerden hangisine uygun olarak ve hangi düzenlemeyle sınırlanabilir?','Milletlerarası hukuka uygun olarak kanunla','16. maddede milletlerarası hukuka uygunluk ve kanunla sınırlama birlikte öngörülür.',['İdari teamüllere uygun olarak yönetmelikle','Milletlerarası hukuka uygun olarak genelgeyle','İdari teamüllere uygun olarak Cumhurbaşkanı kararıyla','Milletlerarası hukuka uygun olarak kurum içi yönergeyle']],
 ],
 trueFalse: [
  [1,'12','1982 Anayasası’na göre temel hak ve hürriyetler, kişinin ailesine karşı ödev ve sorumluluklarını da içerir.','true','12. maddenin ikinci fıkrasında toplum, aile ve diğer kişiler birlikte belirtilmiştir.'],
  [2,'13','1982 Anayasası’nın 13. maddesine göre bir sınırlamanın kanunla yapılmış olması, hakkın özüne dokunulabilmesi için yeterlidir.','false','Kanunla sınırlama koşulu, hakkın özüne dokunmama güvencesini ortadan kaldırmaz. İki koşul birlikte gözetilir.'],
  [2,'14','1982 Anayasası’nda hakları yok etmeye yönelik yorum yasağı yalnız kişileri bağlar, devleti kapsamaz.','false','14. madde bu yorum sınırını hem devlet hem kişiler bakımından düzenler.'],
  [2,'15','1982 Anayasası’na göre olağanüstü hâllerde de suç ve cezalar geçmişe yürütülemez.','true','15. maddenin ikinci fıkrası bu güvenceyi olağanüstü dönemlerde de korur.'],
  [1,'16','1982 Anayasası’na göre yabancıların temel hak ve hürriyetleri milletlerarası hukuka uygun olarak kanunla sınırlanabilir.','true','16. madde iki koşulu birlikte belirtir. Yabancı statüsü bu koşulları ortadan kaldırmaz.'],
 ],
 fillBlank: [
  [1,'12','1982 Anayasası’na göre temel hak ve hürriyetler kişiliğe bağlı, dokunulmaz, devredilmez ve ___ niteliktedir.','vazgeçilmez','12. maddede bu dört nitelik birlikte ifade edilmiştir.',['süreli','şarta bağlı','devredilebilir']],
  [1,'13','1982 Anayasası’nın 13. maddesine göre temel hak ve hürriyetler ancak ___ sınırlanabilir.','kanunla','Kanunla sınırlama zorunluluğu, maddede yer alan diğer güvencelerle birlikte uygulanır.',['yönetmelikle','genelgeyle','yönergeyle']],
  [2,'14','Hakların kötüye kullanılması yasağına aykırı faaliyetlere uygulanacak müeyyideler ___ düzenlenir.','kanunla','14. maddenin son fıkrası düzenleme aracını kanun olarak belirler.',['genelgeyle','yönergeyle','idari kararla']],
  [2,'15','Olağanüstü hâllerde hakların kullanılmasını durduran tedbirin kapsamı bakımından ___ esas alınır.','durumun gerektirdiği ölçü','15. madde durumun gerektirdiği ölçüyü arar. Durdurma ayrıca milletlerarası yükümlülüklerle ve korunan güvencelerle sınırlıdır.',['idarenin sınırsız takdir yetkisi','tedbirin süreye bağlanmamış olması','bütün güvencelerin kaldırılması']],
  [1,'16','Yabancıların temel hak ve hürriyetleri ___ uygun olarak kanunla sınırlanabilir.','milletlerarası hukuka','16. maddede yabancılar bakımından açıkça bu uygunluk koşulu belirtilmiştir.',['idari teamüllere','kurum içi yönergelere','yerel uygulamalara']],
 ],
 flashcard: [
  [1,'12','Temel hak ve hürriyetlerin niteliği','Kişiliğe bağlı, dokunulmaz, devredilmez ve vazgeçilmezdir.','12. madde hakların yanında topluma, aileye ve diğer kişilere karşı ödev ve sorumluluk boyutunu da düzenler.'],
  [2,'13','Olağan sınırlamanın anayasal güvenceleri','Kanunla ve ilgili maddede belirtilen sebeplerle sınırlama; öze dokunmama; Anayasanın sözüne ve ruhuna, demokratik toplum düzeninin ve laik Cumhuriyetin gereklerine, ölçülülüğe uygunluk.','13. maddedeki koşullar birlikte değerlendirilir; yalnız kanun bulunması yeterli değildir.'],
  [2,'14','Hakların kötüye kullanılmasında yorum sınırı','Anayasa, devlete veya kişilere hakları yok etmeyi ya da öngörülenden geniş sınırlamayı amaçlayan faaliyete izin verecek biçimde yorumlanamaz.','14. maddenin ikinci fıkrası hem devlet hem kişiler bakımından sınır koyar.'],
  [2,'15','Durdurma rejimi ve sınırsızlık ayrımı','Savaş, seferberlik veya olağanüstü hâllerde; milletlerarası yükümlülükler ihlal edilmeden, durumun gerektirdiği ölçüde durdurma veya aykırı tedbir mümkündür. İkinci fıkradaki güvenceler korunur.','15. madde olağanüstü durumları sınırsız yetki alanına dönüştürmez.'],
  [1,'16','Yabancıların haklarının sınırlanmasında iki koşul','Milletlerarası hukuka uygunluk ve kanunla düzenleme.','16. madde yabancılar yönünden bu iki koşulu açıkça ifade eder.'],
 ],
 recall: [
  [1,'12','Temel hak ve hürriyetlerin içerdiği ödev ve sorumluluklar hangi muhataplara yöneliktir?','Topluma, aileye ve diğer kişilere.','12. maddenin ikinci fıkrası bu üç muhatabı sayar.'],
  [2,'13','Bir hakkın kanunla sınırlanmasında, sınırlama sebebi yönünden hangi anayasal koşul aranır?','Sınırlama, Anayasanın ilgili maddelerinde belirtilen sebeplere dayanmalıdır.','13. madde yalnız kanunla düzenlemeyi değil, ilgili anayasal sebeplere bağlılığı da arar.'],
  [2,'14','Anayasanın hakları yok etmeye yönelik faaliyete imkân verecek biçimde yorumlanması yasağı kimleri kapsar?','Devleti ve kişileri.','14. maddenin ikinci fıkrası her iki muhatabı da belirtir.'],
  [2,'15','Olağanüstü dönemde de korunan, ceza hukukuna ilişkin iki güvence nedir?','Suç ve cezaların geçmişe yürütülememesi; suçluluğu mahkeme kararıyla saptanıncaya kadar kimsenin suçlu sayılamaması.','15. maddenin ikinci fıkrası bu güvenceleri durdurma rejiminde de korur.'],
  [1,'16','Yabancıların haklarına yönelik sınırlamada kanunun yanında hangi uygunluk koşulu aranır?','Milletlerarası hukuka uygunluk.','16. maddenin açık koşuludur; salt yabancılık statüsü yeterli değildir.'],
 ],
 compass: [
  [2,'12','Bir sözleşmede taraflardan birinin temel hak ve hürriyetlerini bütünüyle diğer tarafa devrettiği belirtilmiştir.\n1982 Anayasası’ndaki hakların niteliği bakımından aşağıdaki değerlendirmelerden hangisi doğrudur?','Temel hak ve hürriyetler devredilmez niteliktedir.','12. madde devredilmezliği açıkça belirtir. Soruda bir hakkın belirli kullanımına ilişkin anlaşma değil, temel hakların bütünüyle devri söz konusudur.',['Temel hakların tümü sözleşmeyle devredilebilir.','Devir yalnız yazılı sözleşmeyle geçerlidir.','Devir yalnız belirli süre için geçerlidir.','Devir tarafların aynı vatandaşlıkta olmasına bağlıdır.']],
  [3,'13','Bir temel hak, ilgili anayasal maddede belirtilen bir sebebe dayanılarak kanunla sınırlanmış; ancak sınırlamanın hakkın özüne dokunduğu saptanmıştır.\n1982 Anayasası’na göre aşağıdakilerden hangisi doğrudur?','Kanun ve sebep koşullarının sağlanması, öze dokunma yasağını ortadan kaldırmaz.','13. maddede öze dokunmama bağımsız bir güvencedir. Diğer koşulların sağlanması bu aykırılığı gidermez.',['Kanunla yapıldığı için sınırlama her durumda geçerlidir.','Sebep bulunduğu için öze dokunulabilir.','Öze dokunmama yalnız yönetmelikler için aranır.','Öze dokunmama yalnız yabancılar için aranır.']],
  [3,'14','Bir kamu makamı Anayasa hükmünü, Anayasada tanınan bir hakkı yok etmeyi amaçlayan faaliyete izin verecek biçimde yorumlamıştır.\n1982 Anayasası’na göre bu yorumla ilgili aşağıdakilerden hangisi doğrudur?','Hakları yok etmeyi amaçlayan faaliyete izin verecek yorum yasaktır.','14. maddenin ikinci fıkrası devlet bakımından da bu yorum sınırını koymaktadır.',['Yorum yasağı yalnız özel kişilere ilişkindir.','Kamu makamları bu yorum sınırının dışındadır.','Yorumun yazılı olması yasağı ortadan kaldırır.','Yasağın uygulanması hakkın ekonomik nitelikte olmasına bağlıdır.']],
  [3,'15','Olağanüstü hâl sırasında bir kişinin düşünce ve kanaatlerini açıklamaya zorlanması öngörülmüştür.\n1982 Anayasası’nın 15. maddesine göre aşağıdaki değerlendirmelerden hangisi doğrudur?','Düşünce ve kanaatleri açıklamaya zorlama, bu dönemde de yasaktır.','15. maddenin ikinci fıkrası bu güvenceyi durdurma rejiminde de korur. Olağanüstü hâl tek başına güvenceyi kaldırmaz.',['Olağanüstü hâl bu güvenceyi kendiliğinden kaldırır.','Zorlama yalnız idari kararla mümkün olur.','Zorlama kişinin vatandaşlığına bakılmaksızın serbesttir.','Güvence yalnız olağan dönemlerde uygulanır.']],
  [2,'16','Yabancıların bir temel hakkının, milletlerarası hukuka uygun olduğu gerekçesiyle yalnız bir genelgeyle sınırlandırılması öngörülmektedir.\n1982 Anayasası’nın 16. maddesine göre hangi koşul eksiktir?','Sınırlamanın kanunla yapılması','16. maddede milletlerarası hukuka uygunluk ve kanunla sınırlama birlikte aranır. Genelge kanun koşulunu karşılamaz.',['Sınırlamanın belediye kararıyla yapılması','Sınırlamanın kurum içi yönergeyle yapılması','Sınırlamanın siyasi parti kararıyla yapılması','Sınırlamanın idari teamüle dayanması']],
 ],
};
export function fundamentalRightsPackage() {
 const w = emptyWorkspace();
 w.topic = 'Temel haklar'; w.subtopic = 'Genel rejim · m.12–16';
 w.source = { title: 'Türkiye Cumhuriyeti Anayasası — AYM', location: 'https://www.anayasa.gov.tr/tr/mevzuat/anayasa/ · m.12–16', checkedAt: '2026-10-09', text: rightsSource };
 w.summary = 'Beş maddeye dayalı altı modda 30 taslak etkinlik. Aynı kazanımlar farklı yöntemlerle pekiştirilir; 30 ayrı hukuki hüküm iddiası yoktur. AYM metni 9 Ekim 2026’da doğrudan okundu; tarihsel dipnotlar kaynak kesitine alınmadı. İkinci resmî kaynak ve kullanıcı incelemesi bekler. Yayımlanmamıştır.';
 w.concepts = Object.entries(objectives).map(([article, objective]) => `m.${article}: ${objective}`);
 w.productionObjectives = w.concepts.join('\n');
 w.productionPlanReason = 'İlk parti beş maddede beş ana kazanımı altı yöntemle çalıştırır. Doğrudan metne dayalı kapsamla sınırlıdır; ileri etiket yalnız koşul uygulaması içeren olaylarda kullanılır. İlave üretim hedefi inceleme sonrası belirlenecek; 950 varsayılan hedef yoktur.';
 w.productionTargets = {};
 w.drafts = (Object.keys(rows) as ProductionMode[]).flatMap(mode => {
   w.productionTargets![mode] = [1, 2, 3].map(level => rows[mode].filter(r => r[0] === level).length) as [number, number, number];
   return rows[mode].map(([difficulty, article, prompt, answer, explanation, distractors], index): Draft => {
     const options = distractors ? [answer, ...distractors] : []; const offset = options.length ? index % options.length : 0;
     return { id: `${rightsPackageId}-${mode}-${index + 1}`, kind: productionModes[mode].kind, productionMode: mode, difficulty, prompt, answer, explanation,
       options: [...options.slice(offset), ...options.slice(0, offset)], status: 'draft',
       source: { title: w.source.title, location: w.source.location, checkedAt: w.source.checkedAt },
       sourceReference: `Türkiye Cumhuriyeti Anayasası m.${article}`, learningObjective: objectives[article] };
   });
 });
 return validateWorkspace(w);
}

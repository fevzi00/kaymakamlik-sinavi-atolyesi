import {pack,section,adminPdf} from './shared.ts';
const constitution='https://www.csgb.gov.tr/Media/smle4xok/t%C3%BCrkiye-cumhuriyeti-anayasas%C4%B1.pdf';
const judgment='https://kararlarbilgibankasi.anayasa.gov.tr/BB/2019/2890';
export const acquisitionSpec=pack('acquisition','İdare Hukuku','Kamulaştırmada ödeme, satın alma ve yargı ayrımı',adminPdf,judgment,{
 a:section('Anayasa m.46','Genel ödeme ilkesi ve taksit istisnasını ayırır.','Devlet ve kamu tüzel kişileri kamu yararı gerektiriyorsa özel taşınmazı kanuni usulle, gerçek karşılığını peşin ödeyerek kamulaştırabilir. Anayasada sayılan program ve projelerde kanun taksit öngörebilir; taksit süresi 5 yılı aşamaz, taksitler eşittir. Doğrudan işleten küçük çiftçinin toprağının bedeli her halde peşin ödenir.',constitution),
 b:section('PDF s.55–57; AYM 2019/2890 §26; 2942 m.3, 8, 10','Ödenek, öncelikli satın alma ve bedel davasını ayırır.','Yeterli ödenek temin edilir. Tapuda kayıtlı özel taşınmazların olağan kamulaştırmasında satın alma usulü önceliklidir. Anlaşma olmazsa idare, taşınmazın bulunduğu yer asliye hukuk mahkemesinden bedel tespiti ve tescil ister. Tahmini bedel için idare içindeki kıymet takdir komisyonu ile mahkemenin bedel belirlemesi aynı işlem değildir.',judgment),
 c:section('PDF s.57; AYM 2019/2890 §26–27','Kamulaştırma işlemi ile bedel/tescil uyuşmazlığını ayırır.','Kamulaştırma kararının iptali idari yargıda; bedel tespiti ve tescil adli yargıda ele alınır. Onaylı imar planı veya ilgili bakanlıkça onaylı özel plan/projeye dayanan hizmette ayrıca kamu yararı kararı ve onayı aranmaz; bu durum bütün kamulaştırma usulünü kaldırmaz. Acele usul ve diğer özel rejimler bu kesitin dışındadır.',judgment),
},{quiz:[
 [1,'a','Anayasa m.46’da kamulaştırma bedeli için genel kural hangisidir?','Gerçek karşılığın peşin ödenmesi','Taksit özel koşullara bağlıdır.',['Bedelin her durumda on yıl ertelenmesi','Bedelin yalnız sembolik belirlenmesi','Bedelin her durumda karşılıksız bırakılması','Bedelin tamamen malikin gelirine bağlanması']],
 [1,'b','Tapuda kayıtlı özel taşınmazın olağan kamulaştırmasında öncelikle hangi usul uygulanır?','Satın alma usulü','2942 m.8.',['Bedelsiz tahsis','Doğrudan ceza infazı','Her durumda acele el koyma','Malikin zorunlu bağışı']],
 [1,'c','Kamulaştırma kararının iptaline ilişkin uyuşmazlık hangi yargı kolunda ele alınır?','İdari yargı','Bedel tespitiyle farklıdır.',['Adli yargıda yalnız bedel davasında','Sayıştay hesap yargısında','Anayasa değişikliği denetiminde','Seçim yargısında']],
 [2,'b','Olağan usulde satın alma ile anlaşma sağlanamazsa bedel tespiti ve tescil için kim hangi mahkemeye başvurur?','İdare, taşınmazın bulunduğu yer asliye hukuk mahkemesine','İdari iptal yolu ile ayrılır.',['Malik, her durumda vergi mahkemesine','İdare, her durumda ceza mahkemesine','Malik, yalnız seçim kuruluna','İdare, yalnız Sayıştaya']],
 [2,'a','Anayasa’nın izin verdiği taksitli kamulaştırmada taksit süresi en çok kaç yıldır?','5','Taksitler eşit ödenir.',['2','3','7','10']],
 [2,'a','Doğrudan işleyen küçük çiftçinin toprağı kamulaştırılırsa ödeme için anayasal özel güvence hangisidir?','Bedelin her halde peşin ödenmesi','Genel taksit imkanından ayrılır.',['Her halde beş yıl taksit','Her halde on yıl taksit','Yalnız hasattan sonra ödeme','Bedelin ödeme dışına çıkarılması']],
 [2,'b','Yeterli ödenek temin edilmeden olağan kamulaştırmaya başlanması hangi gereklilikle çelişir?','Kamulaştırma öncesi ödenek sağlama','AYM’nin açıkladığı 2942 m.3 usulüdür.',['Her olayda acele usul zorunluluğu','Her malikin bağış yapma zorunluluğu','Yalnız vergi mahkemesine gitme','Kamu yararı incelemesinin yasaklığı']],
 [3,'c','Onaylı imar planına dayanan hizmet için m.6 istisnası bakımından hangisi doğrudur?','Ayrıca kamu yararı kararı ve onayı aranmaz; diğer kanuni usul devam eder','İstisna tüm usulü ortadan kaldırmaz.',['Bütün ödeme yükümlülükleri kalkar','Her özel taşınmaza bedelsiz el konabilir','Bedel mahkemesinin yetkisi sona erer','Malikin bütün yargı hakları kaldırılır']],
 [3,'c','I. İşlemin iptali idari yargıdadır. II. Bedel tespiti ve tescil asliye hukuk mahkemesindedir. III. İki uyuşmazlık her durumda seçim kurulundadır. Hangileri doğrudur?','I ve II','İşlem ve bedel yolları farklıdır.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 [3,'a','Anayasa’nın taksite izin verdiği ve küçük çiftçi güvencesine girmeyen bir kamulaştırmada altı yıllık taksit öngörülmüştür. Hangi sonuç doğrudur?','Beş yıllık anayasal üst sınırı aşar','Taksit imkanının varlığı süresiz erteleme değildir.',['Her taksit planı anayasal olarak uygundur','Altı yıl anayasal asgari süredir','Süre sınırı yalnız kiralamadadır','Eşit taksit şartı süre aşımını kendiliğinden giderir']],
 ],trueFalse:[
 [1,'a','Kamulaştırmada anayasal genel kural gerçek karşılığın peşin ödenmesidir.','true','Özel taksit rejimleri ayrıdır.'],
 [2,'c','Bedel tespiti ve tescil davası ile kamulaştırma kararının iptali aynı yargı kolundadır.','false','Adli/idari ayrımı vardır.'],
 [3,'c','Onaylı plan nedeniyle ayrıca kamu yararı kararı aranmaması bütün ödeme ve usul güvencelerini kaldırmaz.','true','İstisna kapsamı sınırlıdır.'],
 ],fillBlank:[
 [1,'b','Tapuda kayıtlı özel taşınmazda olağan kamulaştırma öncesinde ___ usulü önceliklidir.','satın alma','Anlaşma denenir.',['bedelsiz bağış','doğrudan ceza','her durumda acele el koyma']],
 [2,'a','Anayasal taksit üst süresi ___ yıldır.','5','Eşit taksit ilkesi de vardır.',['3','7','10']],
 [3,'c','Kamulaştırma işleminin iptali ___ yargıda görülür.','idari','Bedel ve tescil adli yargıda.',['adli ceza','seçim','hesap']],
 ],flashcard:[
 [1,'a','Kart: Genel ödeme','Gerçek karşılık ve peşin ödeme.','Özel istisna ayrıca aranır.'],
 [2,'b','Kart: Olağan süreç kesiti','Ödenek → öncelikli satın alma → anlaşma yoksa idarenin bedel/tescil davası.','Özel rejimleri genelleme.'],
 [3,'c','Kart: İki yargı yolu','İşlemin iptali: idari. Bedel ve tescil: asliye hukuk.','Davanın konusu belirleyicidir.'],
 ],recall:[
 [1,'a','Doğrudan işleyen küçük çiftçinin toprağında ödeme güvencesini hatırla.','Her halde peşin ödeme.','Anayasa m.46.'],
 [2,'b','İdarenin tahmini bedeli ile mahkemenin bedel tespiti neden aynı işlem değildir?','İlki satın alma teklifine hazırlık, ikincisi anlaşma olmazsa yargısal tespittir.','Aşama ve merci ayrılır.'],
 [3,'c','Onaylı plan istisnasını “bütün usul kalkar” şeklinde okumak neden yanlıştır?','Yalnız ayrıca kamu yararı kararı ve onayı gereğini etkiler; diğer güvenceler devam eder.','İstisnayı dar kapsamıyla uygula.'],
 ],compass:[
 [1,'c','Kamulaştırma kararının hukuka aykırılığını ileri sürüyorsun. Hangi yolu ayırırsın?','İdari iptal davasını','Bedel tespitinden farklı talep.',['Ceza infazı başvurusunu','Seçim kurulu itirazını','Sayıştay hesabını','Yalnız tapu harcı indirimini']],
 [2,'b','Olağan satın almada anlaşma yok; idare bedel ve tescil istiyor. Hangi mercii seçersin?','Taşınmazın bulunduğu yer asliye hukuk mahkemesini','2942 m.10.',['Yalnız vergi mahkemesini','Yalnız ceza mahkemesini','Yalnız seçim kurulunu','Yalnız Sayıştayı']],
 [3,'a','Taksit planında süre ve kişi türünü inceliyorsun. Hangi ikiliyi kontrol edersin?','Beş yıllık üst sınır ve küçük çiftçiye peşin ödeme güvencesini','Taksit yetkisi sınırlıdır.',['On yıllık alt sınır ve her kişiye taksiti','Süresiz erteleme ve bedelsizliği','Yalnız malik yaşı ve tapu harcını','Yalnız idarenin ödeme tercihini']],
 ]});

import {pack,section} from './shared.ts';
const title='İNSAN-HAKLARI.pdf',pdf=`Kullanıcı kaynağı: ${title}`;
const us='https://www.archives.gov/founding-docs/bill-of-rights';
const england='https://www.parliament.uk/about/living-heritage/evolutionofparliament/parliamentaryauthority/revolution/collections1/collections-glorious-revolution/billofrights/';
export const historicRightsSpec=pack('historic-rights','Demokratikleşme ve İnsan Hakları','Hak belgelerinin tarihsel gelişimi',title,pdf,{
 a:section('PDF s.9–10; UK Parliament Bill of Rights','İngiliz belgelerini kendi bağlamında sıralar.','Magna Carta 1215; Petition of Right 1628; Habeas Corpus Act 1679; İngiliz Bill of Rights 1689. Erken belgeler bugünkü tüm insanlara aynı kapsamda evrensel hak listesi sayılmaz; krallık yetkisi ve dönemin temsil ilişkileri önemlidir.',england),
 b:section('PDF s.10–11; ABD Ulusal Arşivi','1776 bildirileri ile 1791 anayasal ekleri ayırır.','Virginia Haklar Bildirisi ve Bağımsızlık Bildirisi 1776; ABD Anayasası 1787; ilk on değişiklikten oluşan Amerikan Bill of Rights 1791. Aynı İngilizce ad, İngiliz 1689 belgesini Amerikan 1791 ekleriyle aynı belge yapmaz.',us),
 c:section('PDF s.11–12 · 1789 Fransa','Doğal hak ve ulusal egemenlik ilkelerini tarihsel bağlamda yorumlar.','1789 İnsan ve Yurttaş Hakları Bildirisi özgürlük, mülkiyet, güvenlik ve baskıya direnme ile ulusal egemenliği vurgular. Evrensel dil ile dönemin bütün gruplara fiilen aynı siyasi hakları tanıması özdeş sayılmaz.',pdf),
}, {
 quiz:[
 [1,'a','1215 tarihli erken İngiliz hak belgesi hangisidir?','Magna Carta','Diğer belgeler sonraki yüzyıllardadır.',['Petition of Right','Habeas Corpus Act','İngiliz Bill of Rights','Act of Settlement']],
 [1,'a','İngiliz Bill of Rights hangi yıldadır?','1689','Amerikan 1791 eklerinden ayrılır.',['1215','1628','1679','1791']],
 [1,'b','Amerikan Bill of Rights hangi anayasal gruptur?','İlk on anayasa değişikliği','1791 ekleri olarak ayrı tutulur.',['1787 metninin bütün maddeleri','İngiliz 1689 belgesinin aynısı','Yalnız 1776 bağımsızlık ilanı','Yalnız 1789 Fransız bildirisi']],
 [2,'a','Petition of Right ile Habeas Corpus Act için doğru tarih sırası hangisidir?','1628 → 1679','İngiliz belgelerinin sırasıdır.',['1679 → 1628','1689 → 1215','1791 → 1787','1789 → 1776']],
 [2,'b','ABD Anayasası ile Amerikan Bill of Rights hangi sıradadır?','1787 → 1791','Ana metin ile sonraki ekler ayrıdır.',['1791 → 1787','1776 → 1689','1689 → 1628','1215 → 1679']],
 [2,'c','1789 İnsan ve Yurttaş Hakları Bildirisi hangi ülke bağlamındadır?','Fransa','İngiliz ve Amerikan belgelerinden ayrılır.',['İngiltere','ABD','Osmanlı','İtalya']],
 [2,'c','1789 Bildirisi’nde egemenliğin kaynağı hangi kavramla ilişkilidir?','Ulus','Krala sınırsız kişisel yetki anlayışından ayrılır.',['Yalnız kraliyet ailesi','Yalnız özel şirketler','Yalnız dış devletler','Yalnız feodal unvan']],
 [3,'b','İngiliz 1689 ile Amerikan 1791 belgeleri için hangisi doğrudur?','Aynı yaygın ad farklı ülkelerde farklı belgeleri ifade eder','Ad benzerliği belge özdeşliği değildir.',['İkisi aynı anayasanın tek maddesidir','İkisi de 1215’te düzenlenmiştir','İkisi de Fransız devrimi kanunudur','İkisi de aynı bağımsızlık ilanıdır']],
 [3,'a','Erken İngiliz belgelerini bugünkü tam evrensel hak düzeniyle özdeşlemek neden sakıncalıdır?','Dönemin sınırlı toplumsal ve siyasi kapsamını göz ardı eder','Tarihsel gelişim aşamalıdır.',['Bu belgelerin hiçbir tarihsel etkisi yoktur','Bütün belgeler yalnız 20. yüzyıldadır','Belge tarihi konu dışıdır','Hepsi Amerikan anayasa ekidir']],
 [3,'c','I. Evrensel hak dili bulunabilir. II. Fiilî siyasi hak kapsamı ayrıca incelenir. III. Evrensel dil, dönemin tüm uygulamalarının eşit olduğunu kesin kanıtlar. Hangileri doğrudur?','I ve II','İlke ifadesi ile tarihsel uygulama ayrılır.',['Yalnız I','Yalnız III','II ve III','I, II ve III']],
 ],trueFalse:[
 [1,'b','Amerikan ilk on anayasa değişikliği 1791 Bill of Rights olarak anılır.','true','İngiliz belgeyle ayrılır.'],
 [2,'a','Magna Carta 1689 İngiliz Bill of Rights’ın başka adıdır.','false','1215 ve 1689 farklı belgelerdir.'],
 [3,'c','Bir belgenin evrensel dili, tarihsel uygulamanın kapsamını incelemeyi gereksiz kılmaz.','true','İlke ve fiilî uygulama ayrılır.'],
 ],fillBlank:[
 [1,'a','Petition of Right ___ tarihli İngiliz belgesidir.','1628','1679 Habeas Corpus’tan ayrılır.',['1215','1679','1791']],
 [2,'b','ABD Anayasasının kabul yılı ___ olarak kaydedilir.','1787','1791 hak ekleri farklıdır.',['1776','1689','1791']],
 [3,'c','1789 Fransız bildirisi egemenliği ___ ile ilişkilendirir.','ulus','Kişisel kraliyet kaynağından ayrılır.',['özel şirket','yalnız kral','yabancı devlet']],
 ],flashcard:[
 [1,'a','Kart: İngiliz zaman çizgisi','1215 → 1628 → 1679 → 1689.','Magna/Petition/Habeas/Bill sırası.'],
 [2,'b','Kart: Amerikan ana metin ve ekler','1787 Anayasa; 1791 ilk on değişiklik.','1776 bildirileri ayrı aşama.'],
 [3,'c','Kart: Dil ve uygulama','Evrensel ilke dili ile fiilî tarihsel kapsam aynı şey değildir.','Tarihsel bağlam korunur.'],
 ],recall:[
 [1,'a','Magna Carta ile İngiliz Bill of Rights yıllarını ayır.','1215 ve 1689.','İki farklı belge.'],
 [2,'b','Bill of Rights adını tek başına görünce hangi iki bilgiyi kontrol edersin?','Ülke ve tarih: İngiltere 1689 veya ABD 1791.','Ad tek başına yeterli değildir.'],
 [3,'c','1789’un evrensel dilinden neden doğrudan tam fiilî eşitlik sonucu kurulamaz?','Uygulama ve siyasi kapsam dönem koşullarına göre ayrıca incelenmelidir.','Normatif ifade ve tarih ayrılır.'],
 ],compass:[
 [1,'a','1215 İngiltere belgesini arıyorsun. Hangi başlığı seçersin?','Magna Carta','Tarih-ülke eşleştirmesidir.',['Amerikan Bill of Rights','Fransız Haklar Bildirisi','ABD Anayasası','Virginia Bildirisi']],
 [2,'b','1689 İngiliz belgesi 1791 Amerikan eklerine karışmış. Uygun düzeltme nedir?','Ülke, tarih ve belge türünü ayrı kaydetmek','Aynı ad farklı belgeler içindir.',['İkisini tek belge saymak','Bütün tarihleri 1776 yapmak','Hepsini Fransız bildirisi saymak','Anayasa ile bildiriyi özdeşlemek']],
 [3,'c','Evrensel cümleden bütün dönemin uygulamasını eşit saymışsın. Ne kontrol edersin?','İlke dili ile fiilî hak kapsamı arasındaki farkı','Tarihsel genelleme sınırlandırılır.',['Yalnız belgenin başlığını','Yalnız alfabe türünü','Yalnız metin uzunluğunu','Yalnız baskı boyutunu']],
 ]});

import type {AuthoredPackage} from '../authoredPackage.ts';
export {section} from '../scope-expansion-02/shared.ts';
export const constitution='https://www.csgb.gov.tr/Media/smle4xok/t%C3%BCrkiye-cumhuriyeti-anayasas%C4%B1.pdf';
export function finalPack(id:string,course:string,topic:string,title:string,url:string,
 sections:AuthoredPackage['sections'],rows:AuthoredPackage['rows']):AuthoredPackage{
 return {id:`final-20261013-${id}`,course,topic,subtopic:'Son üretim partisi — editör kontrolü bekliyor',title,url,sections,rows,
 productionPlanReason:'Son parti sabittir: paket başına 9 klasik ve diğer beş modda üçer etkinlik. Kullanıcı kararıyla yeni üretim kapalıdır; mevcut kimliklerde inceleme, düzeltme ve onay/yayın sürer. Bu kapanış bütün müfredatın eksiksizliği veya yayın onayı değildir.',
 checkedAt:'2026-10-13',reviewNote:'Kullanıcının son üretim kararı kapsamında elle yazılmış özgün taslaklar. Onay ve yayın yok. Altı yöntem aynı kazanımı pekiştirebilir; her etkinlik ayrı klasik soru veya bağımsız bilgi değildir. Seçilen kaynak kesitleri esas alınır, eski notlardaki genellemeler aktarılmaz. Sayısal modeller varsayımsaldır. Teknik doğrulama içerik uzmanı ve kullanıcı onayının yerine geçmez. Bu parti sonrasında yeni soru üretimi kapalıdır; yalnız mevcut içeriklerin inceleme, düzeltme ve yayın işlemleri sürer.'};
}

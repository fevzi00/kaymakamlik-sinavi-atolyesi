import type {AuthoredPackage} from '../authoredPackage.ts';
export {section} from '../scope-expansion-02/shared.ts';
export const constitution='https://www.csgb.gov.tr/Media/smle4xok/t%C3%BCrkiye-cumhuriyeti-anayasas%C4%B1.pdf';
export function deepen(id:string,course:string,topic:string,title:string,url:string,
 sections:AuthoredPackage['sections'],rows:AuthoredPackage['rows']):AuthoredPackage{
 return {id:`scope-20261013d-${id}`,course,topic,subtopic:'Eksik kazanımları derinleştirme — dördüncü parti',title,url,
 checkedAt:'2026-10-13',sections,rows,reviewNote:'Özgün elle yazılmış taslak. Seçilmiş kaynak hükümleri ve açık model varsayımları esas alınır. Otomatik onay/yayın yok. Aynı kazanımın yöntemler arası pekiştirilmesi bağımsız yeni bilgi sayılmaz. Bütün ders kapsamının ve bütün güncel içtihatların tamamlandığı iddiası değildir; kaynak, tek cevap, yakın seçenek ve zorluk için kullanıcı/uzman kontrolü gerekir.'};
}

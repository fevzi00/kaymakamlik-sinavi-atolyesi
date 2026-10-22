import type {AuthoredPackage} from '../authoredPackage.ts';
export {section} from '../scope-expansion-02/shared.ts';
export function pack(id:string,course:string,topic:string,title:string,url:string,
 sections:AuthoredPackage['sections'],rows:AuthoredPackage['rows']):AuthoredPackage {
 return {id:`scope-20261013c-${id}`,course,topic,subtopic:'Kapsam tamamlama çalışması — üçüncü parti',title,url,
 checkedAt:'2026-10-13',sections,rows,
 reviewNote:'Elle yazılmış özgün taslak; otomatik onay ve yayın yok. Belirtilen kaynak kesitleri kullanılmıştır; bütün dersin ve tüm güncel içtihatların tamamlandığı iddiası değildir. Sayısal senaryolar varsayımsal, zorluklar editoryal öneridir. Aynı kazanımın yöntemler arası pekiştirilmesi yeni bağımsız bilgi sayılmaz. Kaynakta eski veya tartışmalı bilgi kesin cevap yapılmaz. Kullanıcı/uzman incelemesi gereklidir.'};
}
export const constitutionUrl='https://www.anayasa.gov.tr/tr/mevzuat/anayasa/';
export const adminPdf='1062935086-I-dare-Hukuku-2026.pdf';
export const historyPdf='İNKILAP-TARİHİ-VE-ATATÜRK-İLKELERİ.pdf';

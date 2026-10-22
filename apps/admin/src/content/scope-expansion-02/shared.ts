import type { AuthoredPackage, EvidenceSection } from '../authoredPackage.ts';

export const urls = {
 constitution: 'https://www.anayasa.gov.tr/tr/mevzuat/anayasa/',
 procurement: 'https://dosyalar.kik.gov.tr/genel/IhaleGovTr/Kanunlar/4734.docx',
 contracts: 'https://dosyalar.kik.gov.tr/genel/IhaleGovTr/Kanunlar/4735.docx',
 tihek: 'https://www.tihek.gov.tr/kategori/pages/Ayrimcilikla-Mucadele-ve-Esitlik',
 tihekApply: 'https://www.tihek.gov.tr/kategori/pages/basvurular',
 kdk: 'https://www.csgb.gov.tr/Media/j3xdosav/6328-say%C4%B1l%C4%B1-kamu-denet%C3%A7ili%C4%9Fi-kurumu-kanunu.pdf',
 elasticity: 'https://openstax.org/books/principles-economics-3e/pages/5-1-price-elasticity-of-demand-and-price-elasticity-of-supply',
 cross: 'https://openstax.org/books/principles-economics-3e/pages/5-4-elasticity-in-areas-other-than-price',
 revenue: 'https://openstax.org/books/principles-economics-3e/pages/5-3-elasticity-and-pricing',
 consumer: 'https://openstax.org/books/principles-economics-3e/pages/6-1-consumption-choices',
 money: 'https://www.tcmb.gov.tr/wps/wcm/connect/ekonomi/hie/icerik/para-video',
 deposit: 'https://www.tcmb.gov.tr/wps/wcm/connect/ekonomi/hie/icerik/kaydi%2Bpara',
 reserves: 'https://herkesicin.tcmb.gov.tr/wps/wcm/connect/ekonomi/hie/icerik/zk%2Bvideo',
 operations: 'https://www.tcmb.gov.tr/wps/wcm/connect/TR/TCMB%2BTR/Main%2BMenu/Temel%2BFaaliyetler/Piyasalar/Acik%2BPiyasa%2BIslemleri/',
 bank: 'https://herkesicin.tcmb.gov.tr/wps/wcm/connect/ekonomi/hie/icerik/mb%2Bne%2Byapar',
 income: 'https://veriportali.tuik.gov.tr/tr/press/53993',
 poverty: 'https://veriportali.tuik.gov.tr/Bulten/Index?p=Yoksulluk-ve-Yasam-Kosullari-Istatistikleri-2025-53994',
 equivalence: 'https://veriportali.tuik.gov.tr/Bulten/Index?dil=1&p=Saglik-Modulu-2025-62059',
};
export function section(reference:string, objective:string, text:string, url:string):EvidenceSection {
 return {reference,objective,text,url};
}
export function scope(id:string, course:string, topic:string, title:string, url:string,
 sections:AuthoredPackage['sections'], rows:AuthoredPackage['rows']):AuthoredPackage {
 return {id:`scope-20261013b-${id}`,course,topic,subtopic:'Kaynaklı kapsam genişletme — ikinci parti',
 title,url,checkedAt:'2026-10-13',sections,rows,
 reviewNote:'Özgün, elle yazılmış taslaklar; otomatik onay veya yayın yok. Kaynakların seçilmiş bölümleri okunarak karşılaştırılmıştır; tam mevzuat veya tüm ders kapsamı iddiası değildir. Sayısal örnekler varsayımsaldır; geçmiş sınav soruları ve kaynak egzersizleri kopyalanmadı. Yöntemler arası pekiştirme ayrı kazanım sayılmaz. Teknik testler uzman içerik onayının yerine geçmez.'};
}

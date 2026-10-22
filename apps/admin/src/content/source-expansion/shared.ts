import { buildAuthoredPackage } from '../authoredPackage.ts';
import type { AuthoredPackage } from '../authoredPackage.ts';

export type ExpansionRows = AuthoredPackage['rows'];
export const sourceFiles = {
 admin: '1062935086-I-dare-Hukuku-2026.pdf',
 citlak: '1071146450-I-DARE-HUKUK-2026-ataberk-c-ıtlak.pdf',
 rights: 'İNSAN-HAKLARI.pdf', history: 'İNKILAP-TARİHİ-VE-ATATÜRK-İLKELERİ.pdf',
 economy: '518931777-Kaymakamlık-icin-Turkiye-ekonomisi.pdf', local: 'mih-secki.pdf',
};
export function expansion(id: string, course: string, topic: string, file: keyof typeof sourceFiles,
 references: [string, string, string][], rows: ExpansionRows): AuthoredPackage {
 return {
  id: `pdf-20261013-${id}`, course, topic, subtopic: 'Kaynaklı kapsam genişletme — ilk parti',
  title: sourceFiles[file], url: `Kullanıcı kaynağı: ${sourceFiles[file]}`, checkedAt: '2026-10-13',
  reviewNote: 'Özgün taslaklar. Fiziksel PDF sayfası belirtilmiştir. Eski istatistikler, tartışmalı genellemeler ve kaynak soruları kopyalanmadı. Teknik doğrulama içerik doğruluğunun uzman onayı değildir. Bu ilk parti konuyu veya sınav kapsamını tamamlanmış saydırmaz; kullanıcı incelemesi ve gerektiğinde güncel mevzuat karşılaştırması bekler.',
  sections: Object.fromEntries(references.map(([key, reference, text]) => [key, {reference, objective: text, text}])), rows,
 };
}
export function workspace(spec: AuthoredPackage) { return buildAuthoredPackage(spec); }

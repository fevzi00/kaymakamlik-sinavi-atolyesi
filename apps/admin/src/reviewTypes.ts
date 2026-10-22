export const reviewChecks = {
 source: 'Bilgiyi resmî kaynakla karşılaştırdım.',
 answer: 'Doğru cevap tek; diğer seçenekler yanlış ama makul.',
 explanation: 'Açıklama cevabı gerekçelendiriyor.',
 language: 'Dil açık; konu, mod ve seviye uygun.',
} as const;
export type ReviewCheck = keyof typeof reviewChecks;
export interface EditorialReview {
 checks: ReviewCheck[]; note: string; reviewedAt: string; contentSnapshot: string;
}
export function validateEditorialReview(value: unknown) {
 if (!value || typeof value !== 'object' || Array.isArray(value)) throw new Error('Geçersiz editör kontrol kaydı.');
 const r=value as Record<string,unknown>;
 if (!Array.isArray(r.checks) || r.checks.some(c=>typeof c!=='string'||!Object.hasOwn(reviewChecks,c)) || new Set(r.checks).size!==r.checks.length || typeof r.note!=='string' || r.note.length>4000 || typeof r.contentSnapshot!=='string' || r.contentSnapshot.length>100000 || typeof r.reviewedAt!=='string' || (r.reviewedAt!=='' && (!/^\d{4}-\d{2}-\d{2}T/.test(r.reviewedAt)||!Number.isFinite(Date.parse(r.reviewedAt))))) throw new Error('Geçersiz editör kontrol alanları.');
}

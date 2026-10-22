export const productionModes = {
  quiz: { label: 'Çoktan seçmeli', kind: 'single_choice' },
  trueFalse: { label: 'Doğru / yanlış', kind: 'true_false' },
  fillBlank: { label: 'Seçenekli boşluk', kind: 'fill_blank' },
  flashcard: { label: 'Bilgi kartları', kind: 'flashcard' },
  recall: { label: 'Önce Hatırla', kind: 'flashcard' },
  compass: { label: 'Karar Pusulası', kind: 'single_choice' },
} as const;
export type ProductionMode = keyof typeof productionModes;
export type ProductionTargets = Partial<Record<ProductionMode, [number | null, number | null, number | null]>>;
export function validateProductionTargets(value: unknown) {
  if (!value || typeof value !== 'object' || Array.isArray(value)) throw new Error('Geçersiz üretim hedefleri.');
  for (const [mode, targets] of Object.entries(value)) {
    if (!Object.hasOwn(productionModes, mode) || !Array.isArray(targets) || targets.length !== 3 || targets.some(n => n !== null && (!Number.isInteger(n) || n < 0 || n > 1000))) throw new Error('Her modda üç seviye için boş veya 0–1000 arası tam sayı hedef gerekli.');
  }
}
export interface ProductionMetadata {
  productionMode?: ProductionMode;
  learningObjective?: string;
  sourceReference?: string;
}
export function validateProductionMetadata(q: Record<string, unknown>) {
  if (q.productionMode !== undefined && (typeof q.productionMode !== 'string' || !Object.hasOwn(productionModes, q.productionMode) || productionModes[q.productionMode as ProductionMode].kind !== q.kind)) throw new Error('Üretim modu içerik türüyle uyumlu değil.');
  for (const key of ['learningObjective', 'sourceReference']) {
    if (q[key] !== undefined && (typeof q[key] !== 'string' || q[key].length > 2000)) throw new Error('Kazanım ve kaynak dayanağı en fazla 2000 karakterlik metin olmalı.');
  }
}

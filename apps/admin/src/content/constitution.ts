import { emptyWorkspace, validateWorkspace } from '../editorial.ts';
import type { Draft, Workspace } from '../editorial.ts';
import { productionModes } from '../productionTypes.ts';
import type { ProductionMode } from '../productionTypes.ts';
import { quiz, trueFalse, fillBlank } from './constitution-set-01.ts';
import type { Row } from './constitution-set-01.ts';
import { flashcard, recall, compass } from './constitution-set-02.ts';
import { constitutionSource } from './constitution-source.ts';

export const packageId = 'constitution-20261009-01';
export const sourceUrl = 'https://www.anayasa.gov.tr/tr/mevzuat/anayasa/';
export const sourceReviewNote = 'AYM HTML metninin 1–11. maddeleri 9 Ekim 2026 tarihinde doğrudan okundu. İkinci resmî kaynak karşılaştırması ve kullanıcı incelemesi bekliyor. Zorluklar editoryal öneridir; ölçülmüş zorluk değildir.';
export const objectives: Record<string, string> = {
  '1': 'Devlet şeklini tanır.', '2': 'Cumhuriyetin niteliklerini ayırt eder.',
  '3': 'Devletin bütünlüğü, dili, bayrağı, marşı ve başkentini tanır.',
  '4': 'Değişiklik ve teklif yasağının kapsamını ayırt eder.',
  '5': 'Devletin amaç ve görevlerini tanır.', '6': 'Egemenliğin aidiyeti ile kullanımını ayırt eder.',
  '7': 'Yasama yetkisinin organını ve devredilmezliğini tanır.',
  '8': 'Yürütmenin aktörünü ve normlara uygunluğunu açıklar.',
  '9': 'Yargının organını, bağımsızlık ve tarafsızlığı tanır.',
  '10': 'Eşitliği, koruyucu tedbirleri ve imtiyaz yasağını ayırt eder.',
  '11': 'Anayasanın bağlayıcılığı ve üstünlüğünü açıklar.',
};
export function constitutionProduction(): Workspace {
  const w = emptyWorkspace();
  w.topic = 'Genel esaslar';
  w.subtopic = '1–11. maddeler · Üretim paketi 01';
  w.summary = 'Anayasa’nın genel esaslarını çalıştıran 120 özgün taslak etkinlik. Altı mod için 20’şer kayıt. Aynı kazanımlar farklı yöntemlerle pekiştirilir; 120 ayrı hukuki bilgi iddiası yoktur. ' + sourceReviewNote;
  w.source = { title: 'Türkiye Cumhuriyeti Anayasası — AYM', location: sourceUrl + ' · maddeler 1–11', checkedAt: '2026-10-09', text: constitutionSource };
  w.concepts = Object.entries(objectives).map(([article, objective]) => `m.${article}: ${objective}`);
  w.productionObjectives = w.concepts.join('\n');
  const groups: Record<ProductionMode, Row[]> = { quiz, trueFalse, fillBlank, flashcard, recall, compass };
  w.drafts = Object.entries(groups).flatMap(([key, rows]) => rows.map(([difficulty, articles, prompt, answer, explanation, distractors], index): Draft => {
    const mode = key as ProductionMode;
    const options = distractors ? [answer, ...distractors] : [];
    // Deterministic answer-position rotation avoids a fixed first-option answer key.
    const offset = options.length ? index % options.length : 0;
    return { id: `${packageId}-${mode}-${String(index + 1).padStart(3, '0')}`, kind: productionModes[mode].kind,
      productionMode: mode, difficulty, prompt, answer, explanation,
      options: [...options.slice(offset), ...options.slice(0, offset)], status: 'draft',
      source: { title: w.source.title, location: sourceUrl, checkedAt: w.source.checkedAt },
      sourceReference: `Türkiye Cumhuriyeti Anayasası m.${articles}`,
      learningObjective: articles.split(', ').map(article => objectives[article]).join(' '),
    };
  }));
  return validateWorkspace(w);
}

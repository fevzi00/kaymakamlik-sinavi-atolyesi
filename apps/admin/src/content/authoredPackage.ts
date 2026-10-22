import { emptyWorkspace, validateWorkspace } from '../editorial.ts';
import type { Draft, Workspace } from '../editorial.ts';
import { productionModes } from '../productionTypes.ts';
import type { ProductionMode } from '../productionTypes.ts';
import type { Row } from './constitution-set-01.ts';

export interface EvidenceSection { reference: string; objective: string; text: string; url?: string }
export interface AuthoredPackage {
  id: string; course: string; topic: string; subtopic: string;
  title: string; url: string; checkedAt: string; reviewNote: string;
  productionPlanReason?: string;
  sections: Record<string, EvidenceSection>;
  rows: Record<ProductionMode, Row[]>;
}

/** Static, hand-authored rows only. Never turns a fact into auto-generated variants. */
export function buildAuthoredPackage(spec: AuthoredPackage): Workspace {
  const w = emptyWorkspace();
  w.course = spec.course; w.topic = spec.topic; w.subtopic = spec.subtopic;
  w.source = { title: spec.title, location: spec.url, checkedAt: spec.checkedAt,
    text: Object.values(spec.sections).map(s => `${s.reference}\n${s.text}`).join('\n\n') };
  w.summary = spec.reviewNote;
  w.concepts = Object.values(spec.sections).map(s => `${s.reference}: ${s.objective}`);
  w.productionObjectives = w.concepts.join('\n');
  w.productionPlanReason = spec.productionPlanReason ?? 'İlk parti, aşağıdaki kaynak kesitleriyle desteklenen kavram ve uygulama ayrımlarını altı yöntemle çalıştırır. Hedef yalnız bu yazılmış taslakların kapsamıdır; dersin nihai içerik hedefi değildir. Yöntemler arası pekiştirme ayrı bilgi veya hüküm diye sayılmaz. Ek hedef, inceleme sonrası yeni kazanımlara göre belirlenir.';
  w.productionTargets = {};
  w.drafts = (Object.keys(productionModes) as ProductionMode[]).flatMap(mode => {
    w.productionTargets![mode] = [1, 2, 3].map(level => spec.rows[mode].filter(r => r[0] === level).length) as [number, number, number];
    return spec.rows[mode].map(([difficulty, key, prompt, answer, explanation, distractors], index): Draft => {
      const section = spec.sections[key];
      if (!section) throw new Error(`Kaynak kesiti bulunamadı: ${spec.id}/${key}`);
      const options = distractors ? [answer, ...distractors] : [];
      const expected = mode === 'quiz' || mode === 'compass' ? 5 : mode === 'fillBlank' ? 4 : 0;
      if (options.length !== expected || new Set(options).size !== options.length) throw new Error(`Geçersiz seçenekler: ${spec.id}/${mode}/${index + 1}`);
      const offset = options.length ? index % options.length : 0;
      return { id: `${spec.id}-${mode}-${index + 1}`, kind: productionModes[mode].kind,
        productionMode: mode, difficulty, prompt, answer, explanation,
        options: [...options.slice(offset), ...options.slice(0, offset)], status: 'draft',
        source: { title: spec.title, location: `${section.url ?? spec.url} · ${section.reference}`, checkedAt: spec.checkedAt },
        sourceReference: section.reference, learningObjective: section.objective };
    });
  });
  if (new Set(w.drafts.map(d => d.prompt.normalize('NFC').toLocaleLowerCase('tr').replace(/\s+/gu, ' ').trim())).size !== w.drafts.length) throw new Error('Paket içinde yinelenen soru kökü var.');
  return validateWorkspace(w);
}

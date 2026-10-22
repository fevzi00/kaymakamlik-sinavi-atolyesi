export const reviewIssues = ['Hatalı', 'Belirsiz', 'Açıklama yetersiz'] as const;
export interface ReviewRow {
  question_id: string; kind: string; prompt: string; article: number;
  expected_answer: string; issues: string[]; note: string;
}
export interface ReviewReport {
  format: 'pilot-review-v1'; pilot_version: 'constitution-v1'; created_at: string;
  source: string; verification: string; reviews: ReviewRow[];
}
export interface PilotReference { kind: string; prompt: string; answer: string; article: number }
const isRecord = (x: unknown): x is Record<string, unknown> => x !== null && typeof x === 'object' && !Array.isArray(x);
export function parseReviewReport(raw: string): ReviewReport {
  if (new TextEncoder().encode(raw).length > 512 * 1024) throw new Error('Rapor en fazla 512 KB olabilir.');
  const data: unknown = JSON.parse(raw);
  if (!isRecord(data) || data.format !== 'pilot-review-v1' || data.pilot_version !== 'constitution-v1' ||
      typeof data.created_at !== 'string' || !Number.isFinite(Date.parse(data.created_at)) ||
      typeof data.source !== 'string' || typeof data.verification !== 'string' ||
      !Array.isArray(data.reviews) || data.reviews.length > 25) throw new Error('Geçerli bir constitution-v1 mobil inceleme raporu gerekli.');
  const seen = new Set<string>();
  const reviews = data.reviews.map((r): ReviewRow => {
    if (!isRecord(r) || typeof r.question_id !== 'string' || !/^constitution-v1-([1-9]|1[0-9]|2[0-5])$/.test(r.question_id) || seen.has(r.question_id) ||
        !['single_choice', 'true_false', 'fill_blank', 'flashcard'].includes(String(r.kind)) || typeof r.prompt !== 'string' ||
        typeof r.expected_answer !== 'string' || !Number.isInteger(r.article) || Number(r.article) < 1 || Number(r.article) > 11 ||
        typeof r.note !== 'string' || r.note.length > 2000 || !Array.isArray(r.issues) ||
        r.issues.some(issue => !(reviewIssues as readonly unknown[]).includes(issue)) || new Set(r.issues).size !== r.issues.length) {
      throw new Error('Rapor geçersiz, yinelenen veya desteklenmeyen bir inceleme satırı içeriyor.');
    }
    seen.add(r.question_id);
    return { question_id: r.question_id, kind: String(r.kind), prompt: r.prompt, article: Number(r.article), expected_answer: r.expected_answer, note: r.note, issues: [...r.issues] as string[] };
  });
  return { format: 'pilot-review-v1', pilot_version: 'constitution-v1', created_at: data.created_at, source: data.source, verification: data.verification, reviews };
}
export function matchesPilot(row: ReviewRow, questions: readonly PilotReference[]): boolean {
  const index = Number(row.question_id.split('-').at(-1)) - 1;
  const q = questions[index];
  return !!q && q.kind === row.kind && q.prompt === row.prompt && q.answer === row.expected_answer && q.article === row.article;
}

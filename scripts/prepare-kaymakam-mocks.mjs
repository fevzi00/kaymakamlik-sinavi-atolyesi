// Select fixed references to already-approved questions; never writes content.
import {readFileSync, writeFileSync} from 'node:fs';
import {createHash} from 'node:crypto';
const source = 'apps/kaymakam_app/assets/content/approved-kaymakam.json';
const target = 'apps/kaymakam_app/assets/content/prepared-mocks-v1.json';
const bank = JSON.parse(readFileSync(source, 'utf8'));
const quotas = [
  ['Atatürk İlkeleri ve İnkılap Tarihi', 8],
  ['Türkiye’nin Sosyo-Ekonomik Yapısı', 8],
  ['Demokratikleşme ve İnsan Hakları', 6],
  ['Anayasa Hukuku', 18], ['İdare Hukuku', 20],
  ['Türkiye’nin İdari Yapısı', 16], ['Türkiye’de Mahalli İdareler', 12],
  ['Ekonomi', 12],
];
const compare = (a, b) => a < b ? -1 : a > b ? 1 : 0;
const rank = value => createHash('sha256').update(value).digest('hex');
const uses = new Map();
const pools = quotas.map(([title, quota]) => {
  const pool = bank.items.filter(item => item.object_type === 'task' &&
    item.kind === 'single_choice' && item.payload.production_mode === 'quiz' &&
    item.payload.subject === title);
  if (new Set(pool.map(item => item.id)).size < quota) throw Error(`Insufficient pool: ${title}`);
  return {quota, pool};
});
const exams = Array.from({length: 20}, (_, index) => {
  const number = index + 1;
  const questionIds = [];
  for (const {quota, pool} of pools) {
    const topics = [...new Set(pool.map(item => item.payload.topic ?? 'Genel'))].sort(compare);
    const selected = new Set();
    let cursor = index % topics.length;
    while (selected.size < quota) {
      const topic = topics[cursor++ % topics.length];
      const candidates = pool.filter(item => !selected.has(item.id) && (item.payload.topic ?? 'Genel') === topic);
      candidates.sort((a, b) => (uses.get(a.id) ?? 0) - (uses.get(b.id) ?? 0) ||
        compare(rank(`${number}:${a.id}`), rank(`${number}:${b.id}`)));
      if (candidates.length === 0) continue;
      const id = candidates[0].id;
      selected.add(id);
      uses.set(id, (uses.get(id) ?? 0) + 1);
    }
    questionIds.push(...selected);
  }
  if (new Set(questionIds).size !== 100) throw Error(`Duplicate IDs in exam ${number}`);
  return {number, questionIds};
});
const output = `${JSON.stringify({format: 'prepared-kaymakam-mocks-v1',
  sourceContentChecksum: bank.checksum, exams}, null, 2)}\n`;
if (process.argv.includes('--check')) {
  if (readFileSync(target, 'utf8') !== output) throw Error('Prepared exam references differ.');
} else writeFileSync(target, output);
console.log(`20 fixed exams, 100 existing questions each; ${uses.size} distinct approved IDs. No questions created or changed.`);

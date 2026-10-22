import { readFileSync } from 'node:fs';
const [id, from, to = from] = process.argv.slice(2);
if (!/^[a-z0-9-]+$/.test(id ?? '')) throw new Error('Kaynak kimliği gerekli.');
const doc = JSON.parse(readFileSync(`tmp/pdfs/source-review-20261013/${id}.json`, 'utf8'));
for (const p of doc.pages.filter(p => p.page >= Number(from) && p.page <= Number(to))) {
 console.log(`\n=== FİZİKSEL PDF SAYFASI ${p.page} ===\n${p.text}`);
}

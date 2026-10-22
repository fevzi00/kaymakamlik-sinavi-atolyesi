import { warnings } from '../editorial.ts';
import type { Draft } from '../editorial.ts';
export function filterDrafts(drafts: Draft[], f: { search: string; kind: string; status: string; warningsOnly: boolean; archive: string }): Draft[] {
  const query = f.search.trim().toLocaleLowerCase('tr');
  return drafts.filter(d => (!f.kind || d.kind === f.kind) && (!f.status || d.status === f.status) &&
    (f.archive === 'all' || (f.archive === 'archived' ? d.archived : !d.archived)) &&
    (!f.warningsOnly || warnings(d).length > 0) &&
    `${d.prompt} ${d.answer} ${d.explanation} ${d.source.title} ${d.source.location}`.toLocaleLowerCase('tr').includes(query));
}

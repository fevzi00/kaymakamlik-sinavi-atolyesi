import type { Library } from './library.ts';
import type { ReviewItem } from '../review.ts';
import { modeOf } from '../production.ts';

export type ReviewFilters = { course: string; workspace: string; mode: string; status: string; search: string };
export const allReviewFilters: ReviewFilters = { course: '', workspace: '', mode: '', status: 'all', search: '' };
export function filterReviewItems(items: ReviewItem[], f: ReviewFilters): ReviewItem[] {
  const query = f.search.toLocaleLowerCase('tr-TR');
  return items.filter(i => (!f.course || i.course === f.course) && (!f.workspace || i.workspaceId === f.workspace) &&
    (!f.mode || modeOf(i.draft) === f.mode) && (f.status === 'all' || (f.status === 'pending' ? i.draft.status !== 'approved' : i.draft.status === f.status)) &&
    `${i.draft.prompt} ${i.draft.answer} ${i.draft.sourceReference ?? ''} ${i.draft.editorialReview?.note ?? ''}`.toLocaleLowerCase('tr-TR').includes(query));
}
/** Distinguish hidden records from a genuinely empty browser library, without writes. */
export function emptyReviewReason(library: Library, active: ReviewItem[]): 'filtered' | 'inactive' | 'empty' {
  if (active.length) return 'filtered';
  return Object.values(library.workspaces).some(w => w.drafts.length) ? 'inactive' : 'empty';
}

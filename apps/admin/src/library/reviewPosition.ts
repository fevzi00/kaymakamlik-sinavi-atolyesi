import type { ReviewFilters } from './reviewList.ts';

export const reviewCursorKey = 'exam-review-cursor-v2';
export const reviewFilterKey = 'exam-review-filters-v2';
export const defaultReviewFilters: ReviewFilters = {course:'',workspace:'',mode:'',status:'draft',search:''};
type Reader = Pick<Storage, 'getItem'>;

/** Version 2 persists across browser restarts. Old pending queues become unreviewed-only. */
export function readReviewFilters(persistent: Reader, session: Reader): ReviewFilters {
  try {
    const saved = persistent.getItem(reviewFilterKey);
    const value = JSON.parse(saved ?? session.getItem('exam-review-filters-v1') ?? 'null');
    if (value && Object.keys(defaultReviewFilters).every(k => typeof value[k] === 'string') && ['pending','draft','review','approved','all'].includes(value.status)) {
      return {...value, status: !saved && value.status === 'pending' ? 'draft' : value.status};
    }
  } catch { /* A damaged or blocked preference must never block access to content. */ }
  return {...defaultReviewFilters};
}

export function readReviewCursor(persistent: Reader, session: Reader): string {
  try { return persistent.getItem(reviewCursorKey) ?? session.getItem('exam-review-cursor-v1') ?? ''; }
  catch { return ''; }
}

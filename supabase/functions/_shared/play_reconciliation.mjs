import {digest} from './play_verification_handler.mjs';
export async function reconcileVoided({google, revoke, markComplete, clock = Date.now}) {
  const endTime = clock(), startTime = endTime - 29 * 86400000;
  let pageToken, count = 0;
  const seen = new Set();
  for (let page = 0; page < 100; page++) {
    const result = await google.voided({startTime, endTime, pageToken});
    if (!result || (result.voidedPurchases != null && !Array.isArray(result.voidedPurchases))) throw new Error('invalid_page');
    for (const item of result.voidedPurchases ?? []) {
      if (typeof item.purchaseToken !== 'string' || !item.purchaseToken || item.purchaseToken.length > 4096 ||
          !Number.isFinite(Number(item.voidedTimeMillis)) || Number(item.voidedTimeMillis) <= 0) throw new Error('invalid_void');
      await revoke(await digest(item.purchaseToken), new Date(Number(item.voidedTimeMillis)).toISOString());
      count++;
    }
    pageToken = result.tokenPagination?.nextPageToken;
    if (!pageToken) { await markComplete(); return count; }
    if (typeof pageToken !== 'string' || seen.has(pageToken)) throw new Error('invalid_pagination');
    seen.add(pageToken);
  }
  throw new Error('sweep_incomplete');
}

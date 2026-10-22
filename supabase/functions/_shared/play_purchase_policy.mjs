// Input must be the authenticated Google Developer API response, never a
// receipt object submitted by a mobile client. No network or database writes.
export const packageName = 'com.serenaedtech.kaymakam';

export function evaluatePlayPurchase(purchase, {productId, allowTest = false}) {
  const rejected = reason => ({eligible: false, reason});
  if (!productId || !purchase) return rejected('configuration');
  const lines = purchase.productLineItem;
  if (!Array.isArray(lines) || lines.length !== 1 || lines[0]?.productId !== productId) {
    return rejected('product_mismatch');
  }
  const state = purchase.purchaseStateContext?.purchaseState;
  if (state === 'PENDING') return rejected('pending');
  if (state !== 'PURCHASED') return rejected('not_purchased');
  if (purchase.testPurchaseContext != null && !allowTest) return rejected('test_purchase');
  const offer = lines[0].productOfferDetails;
  if (!offer || offer.quantity !== 1 || offer.refundableQuantity !== 1 ||
      offer.consumptionState !== 'CONSUMPTION_STATE_YET_TO_BE_CONSUMED' ||
      offer.rentOfferDetails != null || offer.preorderOfferDetails != null) {
    return rejected('unsupported_or_refunded');
  }
  if (!['ACKNOWLEDGEMENT_STATE_PENDING', 'ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED'].includes(purchase.acknowledgementState)) {
    return rejected('acknowledgement_unknown');
  }
  if (!Number.isFinite(Date.parse(purchase.purchaseCompletionTime))) return rejected('missing_completion');
  return {
    eligible: true,
    needsAcknowledgement: purchase.acknowledgementState === 'ACKNOWLEDGEMENT_STATE_PENDING',
    isTest: purchase.testPurchaseContext != null,
  };
}

// Server-only helper. accessToken must originate from our configured Google
// service account, not from the mobile request. HTTP failures never grant access.
export async function fetchPlayPurchase({purchaseToken, accessToken, fetcher = fetch}) {
  if (typeof purchaseToken !== 'string' || purchaseToken.length < 1 || purchaseToken.length > 4096 ||
      /[\s\x00-\x1f]/.test(purchaseToken) || !accessToken) throw new Error('invalid_request');
  const response = await fetcher(
    `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${packageName}/purchases/productsv2/tokens/${encodeURIComponent(purchaseToken)}`,
    {headers: {Authorization: `Bearer ${accessToken}`}, signal: AbortSignal.timeout(10000), redirect: 'error'},
  );
  if (!response.ok) throw new Error('google_verification_unavailable');
  return response.json();
}

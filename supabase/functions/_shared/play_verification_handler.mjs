import {packageName, evaluatePlayPurchase} from './play_purchase_policy.mjs';
export const fullAccessProduct = 'ksatolye_full_access';
const reply = (status, body) => Response.json(body, {status, headers: {'Cache-Control': 'no-store'}});
export const digest = async token => Array.from(new Uint8Array(await crypto.subtle.digest(
  'SHA-256', new TextEncoder().encode(token))), n => n.toString(16).padStart(2, '0')).join('');
export async function readBody(request) {
  if (!request.body) throw new Error('invalid_request');
  const reader = request.body.getReader(); const chunks = []; let size = 0;
  try {
    while (true) {
      const {done, value} = await reader.read(); if (done) break;
      size += value.byteLength;
      if (size > 8192) { await reader.cancel(); throw new Error('invalid_request'); }
      chunks.push(value);
    }
  } finally { reader.releaseLock(); }
  const bytes = new Uint8Array(size); let offset = 0;
  for (const chunk of chunks) { bytes.set(chunk, offset); offset += chunk.length; }
  return JSON.parse(new TextDecoder('utf-8', {fatal: true}).decode(bytes));
}

// No application account: the secret purchase token is the bearer credential.
// Only Google-verified product state grants delivery. Request bodies never
// supply a user ID, price or receipt object. No raw token is logged or stored.
// Live mode is opt-in and requires a fresh server-side revocation sweep.
export function createPlayVerificationHandler({allowRequest, google, saveAccess,
  isVoided = async (_tokenHash) => false, liveReady = async () => false,
  liveEnabled = false, enabled = false, clock = () => new Date()}) {
  return async request => {
    if (liveEnabled) {
      try { if (await liveReady() !== true) return reply(503, {error: 'purchase_verification_disabled'}); }
      catch { return reply(503, {error: 'verification_unavailable'}); }
    }
    if (request.method === 'GET') {
      return enabled
        ? reply(200, {status: 'ready', mode: liveEnabled ? 'live' : 'test', acceptsRealPurchases: liveEnabled,
          productId: fullAccessProduct, packageName})
        : reply(503, {error: 'purchase_verification_disabled'});
    }
    if (request.method !== 'POST') return reply(405, {error: 'method_not_allowed'});
    if (!enabled) return reply(503, {error: 'purchase_verification_disabled'});
    let body;
    try {
      if (!request.headers.get('Content-Type')?.toLowerCase().startsWith('application/json')) throw new Error();
      body = await readBody(request);
      if (!body || Array.isArray(body) || Object.keys(body).some(k => !['productId', 'purchaseToken'].includes(k)) ||
          body.productId !== fullAccessProduct || typeof body.purchaseToken !== 'string' ||
          body.purchaseToken.length < 1 || body.purchaseToken.length > 4096 || /[\s\x00-\x1f]/.test(body.purchaseToken)) throw new Error();
    } catch { return reply(400, {error: 'invalid_request'}); }
    try {
      const tokenHash = await digest(body.purchaseToken);
      if (await allowRequest(tokenHash) !== true) return reply(429, {error: 'try_later'});
      const denied = () => reply(409, {error: 'purchase_not_eligible', tokenHash});
      if (await isVoided(tokenHash)) return denied();
      const verifiedAt = clock().toISOString();
      const purchase = await google.lookup(body.purchaseToken);
      const policy = evaluatePlayPurchase(purchase, {productId: fullAccessProduct, allowTest: true});
      const record = state => saveAccess({tokenHash, productId: fullAccessProduct, state,
        isTest: purchase.testPurchaseContext != null, verifiedAt});
      if (!policy.eligible) {
        if (purchase?.productLineItem?.length === 1 && purchase.productLineItem[0].productId === fullAccessProduct &&
            (purchase.purchaseStateContext?.purchaseState === 'CANCELLED' ||
             purchase.productLineItem[0].productOfferDetails?.refundableQuantity === 0)) await record('revoked');
        if (policy.reason === 'pending') return reply(202, {status: 'pending', tokenHash});
        return denied();
      }
      if (!policy.isTest && !liveEnabled) return reply(409, {error: 'real_purchases_not_enabled'});
      const transactionId = await record('active');
      if (transactionId === null && await isVoided(tokenHash)) return denied();
      if (!/^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i.test(transactionId ?? '')) throw new Error('invalid_record');
      if (policy.needsAcknowledgement) await google.acknowledge(fullAccessProduct, body.purchaseToken);
      const checked = evaluatePlayPurchase(await google.lookup(body.purchaseToken), {productId: fullAccessProduct, allowTest: true});
      if (!checked.eligible || checked.isTest !== policy.isTest || checked.needsAcknowledgement || await isVoided(tokenHash)) {
        await saveAccess({tokenHash, productId: fullAccessProduct, state: 'revoked', isTest: policy.isTest, verifiedAt: clock().toISOString()});
        return denied();
      }
      const issuedAt = clock();
      return reply(200, {status: 'verified', productId: fullAccessProduct, packageName,
        tokenHash, transactionId, acknowledged: true, isTest: policy.isTest,
        verifiedAt: issuedAt.toISOString(), expiresAt: new Date(issuedAt.getTime() + 86400000).toISOString()});
    } catch { return reply(503, {error: 'verification_unavailable'}); }
  };
}

import {packageName} from './play_purchase_policy.mjs';
import {digest, readBody, fullAccessProduct} from './play_verification_handler.mjs';
const reply = status => new Response(null, {status, headers: {'Cache-Control': 'no-store'}});
export function createPlayNotificationHandler({authenticate, verify, revoke, testReceived = async () => {}}) {
  return async request => {
    if (request.method !== 'POST') return reply(405);
    try { if (!await authenticate(request)) return reply(401); }
    catch { return reply(401); }
    let notice;
    try {
      const envelope = await readBody(request);
      if (typeof envelope?.message?.data !== 'string') return reply(400);
      notice = JSON.parse(new TextDecoder('utf-8', {fatal: true}).decode(Uint8Array.from(atob(envelope.message.data), c => c.charCodeAt(0))));
      if (notice.packageName !== packageName) return reply(400);
      if (notice.testNotification) {
        try { await testReceived(); return reply(204); }
        catch { return reply(503); }
      }
    } catch { return reply(400); }
    const entry = notice.voidedPurchaseNotification ?? notice.oneTimeProductNotification;
    if (!entry) return reply(204);
    const token = entry.purchaseToken;
    if (typeof token !== 'string' || !token || token.length > 4096 || /\s/.test(token)) return reply(400);
    try {
      if (notice.voidedPurchaseNotification) {
        if (entry.productType !== 2) return reply(204);
        // Authenticated Google void event is terminal; late PURCHASED cannot undo it.
        const timestamp = Number(notice.eventTimeMillis);
        if (!Number.isFinite(timestamp) || timestamp <= 0 || timestamp > Date.now() + 300000) return reply(400);
        await revoke(await digest(token), new Date(timestamp).toISOString());
      } else {
        if (entry.sku !== fullAccessProduct || ![1, 2].includes(entry.notificationType)) return reply(204);
        const response = await verify(new Request('https://internal.invalid', {method: 'POST',
          headers: {'Content-Type': 'application/json'}, body: JSON.stringify({productId: fullAccessProduct, purchaseToken: token})}));
        if (![200, 202, 409].includes(response.status)) return reply(503);
      }
      return reply(204);
    } catch { return reply(503); }
  };
}

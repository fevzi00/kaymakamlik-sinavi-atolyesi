import {digest} from './play_verification_handler.mjs';
import {reconcileVoided} from './play_reconciliation.mjs';

export function createReconcileHandler({authorize, google, revoke, markComplete}) {
  return async request => {
    if (request.method !== 'POST') return new Response(null, {status: 405});
    const auth = request.headers.get('Authorization') ?? '';
    const token = auth.startsWith('Bearer ') ? auth.slice(7) : '';
    if (!/^[a-f0-9]{64}$/.test(token)) return new Response(null, {status: 401});
    try {
      if (await authorize(await digest(token)) !== true) return new Response(null, {status: 401});
      const count = await reconcileVoided({google, revoke, markComplete});
      return Response.json({status: 'complete', processed: count}, {headers: {'Cache-Control': 'no-store'}});
    } catch {
      return Response.json({error: 'reconciliation_incomplete'}, {status: 503, headers: {'Cache-Control': 'no-store'}});
    }
  };
}

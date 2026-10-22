import {playBackend} from '../_shared/play_backend.ts';
import {createReconcileHandler} from '../_shared/play_reconcile_handler.mjs';
Deno.serve(async (request: Request) => {
  try {
    const backend = playBackend();
    return await createReconcileHandler({google: backend.google,
      authorize: (hash: string) => backend.rpc('is_play_reconcile_authorized', {p_secret_hash: hash}),
      revoke: (hash: string, at: string) => backend.rpc('revoke_play_receipt', {p_token_hash: hash, p_voided_at: at}),
      markComplete: () => backend.rpc('mark_play_reconciled'),
    })(request);
  } catch { return Response.json({error: 'reconciliation_incomplete'}, {status: 503}); }
});

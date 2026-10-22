import {createGooglePlayClient} from './google_play_client.mjs';
import {createPlayVerificationHandler} from './play_verification_handler.mjs';
export function playBackend() {
  const root = Deno.env.get('SUPABASE_URL') ?? '';
  const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
  if (root !== 'https://hblatgplacvdaaokxiwr.supabase.co' || !serviceKey) throw new Error('configuration');
  const rpc = async (name: string, body: unknown = {}) => {
    const response = await fetch(`${root}/rest/v1/rpc/${name}`, {
      method: 'POST', headers: {apikey: serviceKey, Authorization: `Bearer ${serviceKey}`, 'Content-Type': 'application/json'},
      body: JSON.stringify(body), signal: AbortSignal.timeout(10000), redirect: 'error',
    });
    if (!response.ok) throw new Error('database_unavailable');
    const text = await response.text();
    return text ? JSON.parse(text) : null;
  };
  const google = createGooglePlayClient(JSON.parse(Deno.env.get('GOOGLE_PLAY_SERVICE_ACCOUNT_JSON') ?? '{}'));
  const liveEnabled = Deno.env.get('PLAY_LIVE_BILLING_ENABLED') === 'true';
  const verify = createPlayVerificationHandler({
    enabled: liveEnabled || Deno.env.get('PLAY_TEST_VERIFICATION_ENABLED') === 'true', liveEnabled,
    liveReady: () => rpc('is_play_reconciliation_fresh'),
    isVoided: (hash: string) => rpc('is_play_token_voided', {p_token_hash: hash}), google,
    allowRequest: (hash: string) => rpc('take_play_receipt_slot', {p_token_hash: hash}),
    saveAccess: (data: {tokenHash: string; productId: string; state: string; isTest: boolean; verifiedAt: string}) =>
      rpc('record_play_receipt', {p_token_hash: data.tokenHash, p_product_id: data.productId,
        p_state: data.state, p_is_test: data.isTest, p_verified_at: data.verifiedAt}),
  });
  return {rpc, google, verify, root};
}

import {packageName, fetchPlayPurchase} from './play_purchase_policy.mjs';

const oauthUrl = 'https://oauth2.googleapis.com/token';
const baseUrl = `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${packageName}`;
const encode = value => btoa(String.fromCharCode(...new Uint8Array(value)))
  .replaceAll('+', '-').replaceAll('/', '_').replace(/=+$/, '');
const json64 = value => encode(new TextEncoder().encode(JSON.stringify(value)));

// Server-only. Service account material must never originate from a request.
// The credential's token_uri is intentionally ignored: the destination is fixed.
export function createGooglePlayClient(serviceAccount, {fetcher = fetch, clock = Date.now} = {}) {
  if (serviceAccount?.type !== 'service_account' ||
      !/^[^\s@]+@[^\s@]+\.iam\.gserviceaccount\.com$/.test(serviceAccount.client_email ?? '') ||
      !serviceAccount.private_key?.startsWith('-----BEGIN PRIVATE KEY-----')) {
    throw new Error('invalid_server_credentials');
  }
  let cached, pending;
  async function refresh() {
    const seconds = Math.floor(clock() / 1000);
    const unsigned = `${json64({alg: 'RS256', typ: 'JWT'})}.${json64({
      iss: serviceAccount.client_email,
      scope: 'https://www.googleapis.com/auth/androidpublisher',
      aud: oauthUrl, iat: seconds, exp: seconds + 3600,
    })}`;
    const pem = serviceAccount.private_key.replace(/-----[^-]+-----|\s/g, '');
    const key = await crypto.subtle.importKey('pkcs8',
      Uint8Array.from(atob(pem), c => c.charCodeAt(0)),
      {name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256'}, false, ['sign']);
    const signature = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', key, new TextEncoder().encode(unsigned));
    const response = await fetcher(oauthUrl, {
      method: 'POST', headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: new URLSearchParams({grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
        assertion: `${unsigned}.${encode(signature)}`}),
      signal: AbortSignal.timeout(10000), redirect: 'error',
    });
    if (!response.ok) throw new Error('google_auth_unavailable');
    const result = await response.json();
    if (typeof result.access_token !== 'string' || !result.access_token ||
        !Number.isFinite(result.expires_in) || result.expires_in <= 60) {
      throw new Error('google_auth_unavailable');
    }
    cached = {token: result.access_token, until: clock() + (Math.min(result.expires_in, 3600) - 60) * 1000};
    return cached.token;
  }
  async function accessToken() {
    if (cached && cached.until > clock()) return cached.token;
    pending ??= refresh().finally(() => { pending = undefined; });
    return pending;
  }
  return {
    async voided({startTime, endTime, pageToken}) {
      const url = new URL(`${baseUrl}/purchases/voidedpurchases`);
      url.search = new URLSearchParams({startTime: String(startTime), endTime: String(endTime),
        type: '0', maxResults: '100', ...(pageToken ? {token: pageToken} : {})}).toString();
      const response = await fetcher(url, {headers: {Authorization: `Bearer ${await accessToken()}`},
        signal: AbortSignal.timeout(10000), redirect: 'error'});
      if (!response.ok) throw new Error('google_voided_unavailable');
      return response.json();
    },
    async lookup(purchaseToken) {
      return fetchPlayPurchase({purchaseToken, accessToken: await accessToken(), fetcher});
    },
    async acknowledge(productId, purchaseToken) {
      const response = await fetcher(`${baseUrl}/purchases/products/${encodeURIComponent(productId)}/tokens/${encodeURIComponent(purchaseToken)}:acknowledge`, {
        method: 'POST', headers: {Authorization: `Bearer ${await accessToken()}`, 'Content-Type': 'application/json'},
        body: '{}', signal: AbortSignal.timeout(10000), redirect: 'error',
      });
      if (!response.ok) throw new Error('google_acknowledgement_unavailable');
    },
  };
}

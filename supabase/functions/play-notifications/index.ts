import {createRemoteJWKSet, jwtVerify} from 'npm:jose@6.2.12';
import {playBackend} from '../_shared/play_backend.ts';
import {createPlayNotificationHandler} from '../_shared/play_notification.mjs';
const keys = createRemoteJWKSet(new URL('https://www.googleapis.com/oauth2/v3/certs'));
let handler: (request: Request) => Promise<Response>;
Deno.serve(async (request: Request) => {
  try {
    const email = Deno.env.get('PLAY_PUBSUB_SERVICE_ACCOUNT');
    const audience = 'https://hblatgplacvdaaokxiwr.supabase.co/functions/v1/play-notifications';
    if (!email || !email.endsWith('.iam.gserviceaccount.com')) return new Response(null, {status: 503});
    if (!handler) {
      const backend = playBackend();
      handler = createPlayNotificationHandler({
        authenticate: async (req: Request) => {
          const auth = req.headers.get('Authorization') ?? '';
          if (!auth.startsWith('Bearer ') || auth.length > 8192) return false;
          const {payload} = await jwtVerify(auth.slice(7), keys, {
            algorithms: ['RS256'], issuer: ['https://accounts.google.com', 'accounts.google.com'], audience,
            requiredClaims: ['exp', 'iat', 'email', 'email_verified'], maxTokenAge: '2h',
          });
          return payload.email === email && payload.email_verified === true;
        },
        verify: backend.verify,
        testReceived: () => backend.rpc('mark_play_notification_test'),
        revoke: (hash: string, at: string) => backend.rpc('revoke_play_receipt', {p_token_hash: hash, p_voided_at: at}),
      });
    }
    return await handler(request);
  } catch { return new Response(null, {status: 503}); }
});

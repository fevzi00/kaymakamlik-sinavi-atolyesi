import {playBackend} from '../_shared/play_backend.ts';

// No CORS: this endpoint is currently for the native Android app only.
// No app account: the Play purchase token is the credential, verified by Google.
let handler: ((request: Request) => Promise<Response>) | undefined;
Deno.serve(async (request: Request) => {
  if (Deno.env.get('PLAY_TEST_VERIFICATION_ENABLED') !== 'true' && Deno.env.get('PLAY_LIVE_BILLING_ENABLED') !== 'true') {
    return Response.json({error: 'purchase_verification_disabled'}, {status: 503});
  }
  try {
    if (!handler) {
      handler = playBackend().verify;
    }
    return await handler!(request);
  } catch {
    return Response.json({error: 'verification_unavailable'}, {status: 503, headers: {'Cache-Control': 'no-store'}});
  }
});

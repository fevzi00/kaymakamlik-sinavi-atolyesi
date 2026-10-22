import {test} from 'node:test';
import assert from 'node:assert/strict';
import {createGooglePlayClient} from '../functions/_shared/google_play_client.mjs';

test('OAuth signs RS256 with fixed audience/scope and caches concurrent requests', async () => {
  const pair = await crypto.subtle.generateKey({name: 'RSASSA-PKCS1-v1_5', modulusLength: 2048,
    publicExponent: new Uint8Array([1, 0, 1]), hash: 'SHA-256'}, true, ['sign', 'verify']);
  const privateKey = Buffer.from(await crypto.subtle.exportKey('pkcs8', pair.privateKey)).toString('base64');
  const credentials = {type: 'service_account', client_email: 'billing@project.iam.gserviceaccount.com',
    private_key: `-----BEGIN PRIVATE KEY-----\n${privateKey}\n-----END PRIVATE KEY-----`, token_uri: 'https://untrusted.invalid'};
  let oauthCalls = 0, now = 1000000;
  const client = createGooglePlayClient(credentials, {clock: () => now, fetcher: async (url, options) => {
    if (url === 'https://oauth2.googleapis.com/token') {
      oauthCalls++;
      const [header, payload, signature] = options.body.get('assertion').split('.');
      assert.equal(JSON.parse(Buffer.from(header, 'base64url')).alg, 'RS256');
      const claims = JSON.parse(Buffer.from(payload, 'base64url'));
      assert.equal(claims.aud, url); assert.equal(claims.iss, credentials.client_email);
      assert.equal(claims.scope, 'https://www.googleapis.com/auth/androidpublisher');
      assert.equal(claims.exp - claims.iat, 3600);
      assert.equal(await crypto.subtle.verify('RSASSA-PKCS1-v1_5', pair.publicKey,
        Buffer.from(signature, 'base64url'), new TextEncoder().encode(`${header}.${payload}`)), true);
      return Response.json({access_token: 'server-oauth-token', expires_in: 3600});
    }
    assert.ok(url.startsWith('https://androidpublisher.googleapis.com/androidpublisher/v3/applications/com.serenaedtech.kaymakam/'));
    assert.equal(options.headers.Authorization, 'Bearer server-oauth-token');
    assert.equal(options.redirect, 'error');
    return Response.json({});
  }});
  await Promise.all([client.lookup('token'), client.lookup('token')]);
  await client.acknowledge('ksatolye_full_access', 'token');
  assert.equal(oauthCalls, 1);
  now += 3600000; await client.lookup('token'); assert.equal(oauthCalls, 2);
});

test('untrusted credentials cannot supply a redirect or custom OAuth host', () => {
  assert.throws(() => createGooglePlayClient({type: 'service_account', client_email: 'attacker@example.com', private_key: 'bad'}),
    {message: 'invalid_server_credentials'});
});

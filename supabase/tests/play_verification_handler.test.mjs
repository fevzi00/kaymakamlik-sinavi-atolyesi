import {test} from 'node:test';
import assert from 'node:assert/strict';
import {createPlayVerificationHandler, fullAccessProduct} from '../functions/_shared/play_verification_handler.mjs';
import {createHash} from 'node:crypto';

const tokenHash = createHash('sha256').update('private-token').digest('hex');
const request = (body = {productId: fullAccessProduct, purchaseToken: 'private-token'}, headers = {}) => new Request('https://example.test', {
  method: 'POST', headers: {'Content-Type': 'application/json', ...headers}, body: JSON.stringify(body),
});
function setup(overrides = {}) {
  const events = [];
  const purchase = {
    testPurchaseContext: {fopType: 'TEST'},
    purchaseStateContext: {purchaseState: 'PURCHASED'}, purchaseCompletionTime: '2026-10-17T00:00:00Z',
    acknowledgementState: 'ACKNOWLEDGEMENT_STATE_PENDING',
    productLineItem: [{productId: fullAccessProduct, productOfferDetails: {
      quantity: 1, refundableQuantity: 1, consumptionState: 'CONSUMPTION_STATE_YET_TO_BE_CONSUMED',
    }}],
  };
  const dependencies = {
    enabled: true,
    allowRequest: async hash => { assert.equal(hash, tokenHash); events.push('rate'); return true; },
    google: {
      lookup: async () => { events.push('google'); return purchase; },
      acknowledge: async () => { events.push('ack'); purchase.acknowledgementState = 'ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED'; },
    },
    saveAccess: async data => { events.push(data); return '22222222-2222-4222-8222-222222222222'; },
    ...overrides,
  };
  return {handler: createPlayVerificationHandler(dependencies), purchase, events, dependencies};
}

test('disabled and wrong method do no work', async () => {
  const {handler, events} = setup({enabled: false});
  assert.equal((await handler(request())).status, 503); assert.deepEqual(events, []);
  const active = setup();
  assert.equal((await active.handler(new Request('https://example.test', {method: 'PUT'}))).status, 405);
  assert.deepEqual(active.events, []);
});

test('readiness advertises test-only mode without Google or database work', async () => {
  const {handler, events} = setup();
  const response = await handler(new Request('https://example.test'));
  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), {status: 'ready', mode: 'test', acceptsRealPurchases: false,
    packageName: 'com.serenaedtech.kaymakam', productId: fullAccessProduct});
  assert.equal(response.headers.get('Cache-Control'), 'no-store');
  assert.deepEqual(events, []);
  assert.equal((await setup({enabled: false}).handler(new Request('https://example.test'))).status, 503);
});
test('purchase verification works without app authentication or account creation', async () => {
  const {handler} = setup();
  assert.equal(request().headers.has('Authorization'), false);
  assert.equal((await handler(request())).status, 200);
});
test('strict payload rejects owner injection, wrong products and oversized/chunked requests', async () => {
  const {handler, events} = setup();
  for (const body of [null, [], {productId: 'other', purchaseToken: 't'},
    {productId: 'kaymakam_full_access', purchaseToken: 't'},
    {productId: fullAccessProduct, purchaseToken: 'bad\ntoken'},
    {productId: fullAccessProduct, purchaseToken: 't', userId: 'forged-user'},
    {productId: fullAccessProduct, purchaseToken: 't', price: 0},
    {productId: fullAccessProduct, purchaseToken: 't'.repeat(9000)}]) {
    assert.equal((await handler(request(body))).status, 400);
  }
  const stream = new ReadableStream({start(c) { c.enqueue(new Uint8Array(8193)); c.close(); }});
  assert.equal((await handler(new Request('https://example.test', {method: 'POST',
    headers: {Authorization: 'Bearer x', 'Content-Type': 'application/json'}, body: stream, duplex: 'half'}))).status, 400);
  assert.deepEqual(events, []);
});
test('rate limit prevents Google work', async () => {
  const {handler, events} = setup({allowRequest: async () => false});
  assert.equal((await handler(request())).status, 429); assert.deepEqual(events, []);
});
test('test receipt delivered durably before ack then revalidated; no token returned', async () => {
  const {handler, events} = setup();
  const response = await handler(request());
  assert.equal(response.status, 200);
  const result = await response.json();
  assert.equal(Date.parse(result.expiresAt)-Date.parse(result.verifiedAt), 86400000);
  delete result.expiresAt; delete result.verifiedAt;
  assert.deepEqual(result, {status: 'verified', tokenHash, productId: fullAccessProduct,
    packageName: 'com.serenaedtech.kaymakam', transactionId: '22222222-2222-4222-8222-222222222222', acknowledged: true, isTest: true});
  assert.equal(events[2].state, 'active'); assert.match(events[2].tokenHash, /^[a-f0-9]{64}$/);
  assert.equal('userId' in events[2], false);
  assert.equal(JSON.stringify(events).includes('private-token'), false);
  assert.deepEqual(events.filter(e => typeof e === 'string'), ['rate', 'google', 'ack', 'google']);
  assert.equal(response.headers.get('Cache-Control'), 'no-store');
});
test('real money and pending purchases never activate or acknowledge', async () => {
  for (const variant of ['real', 'pending']) {
    const {handler, purchase, events} = setup();
    if (variant === 'real') delete purchase.testPurchaseContext;
    if (variant === 'pending') purchase.purchaseStateContext.purchaseState = 'PENDING';
    assert.equal((await handler(request())).status, variant === 'pending' ? 202 : 409);
    assert.deepEqual(events, ['rate', 'google']);
  }
});
test('database failure prevents ack and response never exposes private exception', async () => {
  const {handler, events} = setup({saveAccess: async () => { throw new Error('private-token secret'); }});
  const response = await handler(request());
  assert.equal(response.status, 503); assert.deepEqual(await response.json(), {error: 'verification_unavailable'});
  assert.deepEqual(events, ['rate', 'google']);
});
test('failed ack is retryable and does not claim verified', async () => {
  const state = setup();
  state.dependencies.google.acknowledge = async () => { throw new Error('private'); };
  assert.equal((await state.handler(request())).status, 503);
  state.purchase.acknowledgementState = 'ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED';
  assert.equal((await state.handler(request())).status, 200);
});
test('refund revokes the token receipt, no acknowledgement', async () => {
  const {handler, purchase, events} = setup();
  purchase.productLineItem[0].productOfferDetails.refundableQuantity = 0;
  assert.equal((await handler(request())).status, 409);
  assert.equal(events[2].state, 'revoked'); assert.equal(events.includes('ack'), false);
  events.length = 0; purchase.productLineItem[0].productId = 'foreign';
  assert.equal((await handler(request())).status, 409); assert.deepEqual(events, ['rate', 'google']);
});
test('cancellation during acknowledgement is not reported as verified', async () => {
  const state = setup();
  state.dependencies.google.acknowledge = async () => {
    state.purchase.acknowledgementState = 'ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED';
    state.purchase.purchaseStateContext.purchaseState = 'CANCELLED';
  };
  assert.equal((await state.handler(request())).status, 409);
  assert.equal(state.events.at(-1).state, 'revoked');
});

test('live purchases require explicit mode and fresh reconciliation', async () => {
  const blocked = setup({liveEnabled: true});
  assert.equal((await blocked.handler(request())).status, 503);
  assert.deepEqual(blocked.events, []);
  const live = setup({liveEnabled: true, liveReady: async () => true});
  delete live.purchase.testPurchaseContext;
  const result = await live.handler(request());
  assert.equal(result.status, 200);
  assert.equal((await result.json()).isTest, false);
  assert.equal((await (await live.handler(new Request('https://example.test'))).json()).acceptsRealPurchases, true);
});
test('durable void denies before ack and prevents regrant during acknowledgement', async () => {
  const denied = setup({isVoided: async () => true});
  assert.equal((await denied.handler(request())).status, 409);
  assert.deepEqual(denied.events, ['rate']);
  let revoked = false;
  const racing = setup({isVoided: async () => revoked});
  racing.dependencies.google.acknowledge = async () => { revoked = true; racing.purchase.acknowledgementState='ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED'; };
  const response = await racing.handler(request());
  assert.equal(response.status, 409);
  assert.equal((await response.json()).tokenHash, tokenHash);
});

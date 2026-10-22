import {test} from 'node:test';
import assert from 'node:assert/strict';
import {evaluatePlayPurchase, fetchPlayPurchase} from '../functions/_shared/play_purchase_policy.mjs';

const options = {productId: 'ksatolye_full_access'};
const valid = () => ({
  purchaseStateContext: {purchaseState: 'PURCHASED'},
  purchaseCompletionTime: '2026-10-17T10:00:00Z',
  acknowledgementState: 'ACKNOWLEDGEMENT_STATE_PENDING',
  productLineItem: [{productId: options.productId, productOfferDetails: {
    quantity: 1, refundableQuantity: 1, consumptionState: 'CONSUMPTION_STATE_YET_TO_BE_CONSUMED',
  }}],
});

test('Google-verified ownership needs no application account identifier', () => {
  assert.equal(evaluatePlayPurchase(valid(), options).eligible, true);
  assert.equal('obfuscatedExternalAccountId' in valid(), false);
});

test('valid one-time purchase is eligible; acknowledgement is still required', () => {
  assert.deepEqual(evaluatePlayPurchase(valid(), options), {eligible: true, needsAcknowledgement: true, isTest: false});
  const receipt = valid();
  receipt.acknowledgementState = 'ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED';
  assert.equal(evaluatePlayPurchase(receipt, options).needsAcknowledgement, false);
  // No orderId required: promo purchases may legitimately omit it.
});

test('pending, cancelled, unknown states and incomplete records never qualify', () => {
  for (const state of ['PENDING', 'CANCELLED', 'PURCHASE_STATE_UNSPECIFIED', undefined]) {
    const receipt = valid(); receipt.purchaseStateContext.purchaseState = state;
    assert.equal(evaluatePlayPurchase(receipt, options).eligible, false);
  }
  const receipt = valid(); delete receipt.purchaseCompletionTime;
  assert.equal(evaluatePlayPurchase(receipt, options).eligible, false);
  receipt.purchaseCompletionTime = '2026-10-17T10:00:00Z';
  delete receipt.acknowledgementState;
  assert.equal(evaluatePlayPurchase(receipt, options).eligible, false);
});

test('wrong product and multiple products fail closed', () => {
  assert.equal(evaluatePlayPurchase(valid(), {...options, productId: 'different'}).eligible, false);
  const receipt = valid(); receipt.productLineItem.push(receipt.productLineItem[0]);
  assert.equal(evaluatePlayPurchase(receipt, options).eligible, false);
});

test('refunded, consumed, rental and multi-quantity products are rejected', () => {
  for (const patch of [
    {refundableQuantity: 0}, {quantity: 2}, {consumptionState: 'CONSUMPTION_STATE_CONSUMED'},
    {consumptionState: undefined}, {rentOfferDetails: {}}, {preorderOfferDetails: {}},
  ]) {
    const receipt = valid(); Object.assign(receipt.productLineItem[0].productOfferDetails, patch);
    assert.equal(evaluatePlayPurchase(receipt, options).eligible, false);
  }
});

test('test purchases require explicit test environment permission', () => {
  const receipt = valid(); receipt.testPurchaseContext = {fopType: 'TEST'};
  assert.equal(evaluatePlayPurchase(receipt, options).eligible, false);
  assert.equal(evaluatePlayPurchase(receipt, {...options, allowTest: true}).isTest, true);
});

test('Google lookup pins package and host and safely encodes token', async () => {
  const receipt = await fetchPlayPurchase({purchaseToken: 'token/with?path', accessToken: 'server-token',
    fetcher: async (url, init) => {
      assert.equal(url, 'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/com.serenaedtech.kaymakam/purchases/productsv2/tokens/token%2Fwith%3Fpath');
      assert.equal(init.headers.Authorization, 'Bearer server-token');
      return Response.json(valid());
    }});
  assert.equal(evaluatePlayPurchase(receipt, options).eligible, true);
});

test('Google failure never echoes response body or unlocks access', async () => {
  await assert.rejects(fetchPlayPurchase({purchaseToken: 'token', accessToken: 'server-token',
    fetcher: async () => new Response('private-token-data', {status: 403})}),
    {message: 'google_verification_unavailable'});
  await assert.rejects(fetchPlayPurchase({purchaseToken: 'bad\ntoken', accessToken: 'server-token'}),
    {message: 'invalid_request'});
});

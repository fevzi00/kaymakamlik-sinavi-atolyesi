import {test} from 'node:test';
import assert from 'node:assert/strict';
import {createPlayNotificationHandler} from '../functions/_shared/play_notification.mjs';
import {reconcileVoided} from '../functions/_shared/play_reconciliation.mjs';
const envelope = notice => new Request('https://example.test', {method:'POST', headers:{'Content-Type':'application/json'},
  body: JSON.stringify({message:{data:Buffer.from(JSON.stringify({packageName:'com.serenaedtech.kaymakam', eventTimeMillis:String(Date.now()),...notice})).toString('base64')}})});

test('delivery marker requires authenticated app-bound test and durable write', async () => {
  let authenticated=false, writes=0;
  const handler=createPlayNotificationHandler({authenticate:async()=>authenticated,
    verify:async()=>{throw new Error('not a purchase');},revoke:async()=>{throw new Error('not a refund');},
    testReceived:async()=>{writes++;}});
  assert.equal((await handler(envelope({testNotification:{version:'1.0'}}))).status,401);
  assert.equal(writes,0);
  authenticated=true;
  assert.equal((await handler(envelope({packageName:'foreign',testNotification:{version:'1.0'}}))).status,400);
  assert.equal(writes,0);
  assert.equal((await handler(envelope({testNotification:{version:'1.0'}}))).status,204);
  assert.equal(writes,1);
  const fail=createPlayNotificationHandler({authenticate:async()=>true,testReceived:async()=>{throw new Error('private');}});
  assert.equal((await fail(envelope({testNotification:{version:'1.0'}}))).status,503);
});
test('notifications authenticate first, bind package, reverify and retry failures', async () => {
  const events = [];
  const dependencies = {authenticate:async()=>false, verify:async()=>{events.push('verify');return new Response(null,{status:200});},revoke:async(hash)=>events.push(hash)};
  const notice = {oneTimeProductNotification:{sku:'ksatolye_full_access',purchaseToken:'private',notificationType:1}};
  assert.equal((await createPlayNotificationHandler(dependencies)(envelope(notice))).status,401);
  assert.equal(events.length,0);
  dependencies.authenticate=async()=>true;
  const handler=createPlayNotificationHandler(dependencies);
  assert.equal((await handler(envelope({packageName:'foreign',...notice}))).status,400);
  assert.equal((await handler(envelope(notice))).status,204);
  assert.deepEqual(events,['verify']);
  const fail=createPlayNotificationHandler({...dependencies,verify:async()=>new Response(null,{status:503})});
  assert.equal((await fail(envelope(notice))).status,503);
  assert.equal((await handler(envelope({voidedPurchaseNotification:{purchaseToken:'private',productType:2}}))).status,204);
  assert.match(events[1],/^[a-f0-9]{64}$/);
  assert.equal(JSON.stringify(events).includes('private'),false);
});
test('reconciliation paginates and only marks healthy after all writes succeed', async () => {
  const calls=[], revoked=[]; let completed=0;
  const deps={google:{voided:async request=>{calls.push(request);return {voidedPurchases:[{purchaseToken:'private',voidedTimeMillis:String(Date.now()-10000)}],...(request.pageToken?{}:{tokenPagination:{nextPageToken:'second'}})};}},
    revoke:async hash=>revoked.push(hash),markComplete:async()=>completed++};
  assert.equal(await reconcileVoided(deps),2);
  assert.equal(completed,1); assert.equal(calls[1].pageToken,'second');
  assert.equal(calls[0].endTime,calls[1].endTime);
  assert.equal(revoked[0],revoked[1]);
  await assert.rejects(reconcileVoided({...deps,revoke:async()=>{throw Error('db');}}));
  assert.equal(completed,1);
  await assert.rejects(reconcileVoided({...deps,google:{voided:async()=>({tokenPagination:{nextPageToken:'loop'}})}}));
  assert.equal(completed,1);
});

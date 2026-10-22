import {test} from 'node:test';
import assert from 'node:assert/strict';
import {createReconcileHandler} from '../functions/_shared/play_reconcile_handler.mjs';
import {digest} from '../functions/_shared/play_verification_handler.mjs';

test('scheduler authentication hashes credential and never starts Google work on denial',async()=>{
  let allowed=false, calls=0, marked=0, received;
  const secret='a'.repeat(64);
  const handler=createReconcileHandler({
    authorize:async hash=>{received=hash;return allowed;},
    google:{voided:async()=>{calls++;return {};}},
    revoke:async()=>{},markComplete:async()=>{marked++;},
  });
  const request=token=>new Request('https://local',{method:'POST',headers:{Authorization:`Bearer ${token}`}});
  assert.equal((await handler(request('short'))).status,401);
  assert.equal(received,undefined);
  assert.equal((await handler(request(secret))).status,401);
  assert.equal(received,await digest(secret));
  assert.equal(calls,0);
  allowed=true;
  const result=await handler(request(secret));
  assert.equal(result.status,200);assert.equal(calls,1);assert.equal(marked,1);
  assert.doesNotMatch(await result.text(),new RegExp(secret));
});

test('scheduler RPC or Google failure does not advance freshness',async()=>{
  let marked=0;
  for(const step of ['auth','google']){
    const handler=createReconcileHandler({
      authorize:async()=>{if(step==='auth')throw new Error('private');return true;},
      google:{voided:async()=>{throw new Error('private');}},revoke:async()=>{},
      markComplete:async()=>{marked++;},
    });
    const response=await handler(new Request('https://local',{method:'POST',headers:{Authorization:`Bearer ${'b'.repeat(64)}`}}));
    assert.equal(response.status,503);assert.doesNotMatch(await response.text(),/private/);
  }
  assert.equal(marked,0);
});

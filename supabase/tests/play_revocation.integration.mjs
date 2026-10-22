import {test} from 'node:test';
import assert from 'node:assert/strict';
import {PGlite} from '@electric-sql/pglite';
import {readFileSync} from 'node:fs';
import {buildPlayBackendSql} from '../../scripts/prepare-play-backend.mjs';
test('revocation survives replays and installation; RPCs are server-only', async t=>{
  const db=new PGlite();t.after(()=>db.close());
  await db.exec('create role anon; create role authenticated; create role service_role bypassrls; grant usage on schema public to anon,authenticated,service_role;');
  await db.exec(buildPlayBackendSql().sql);
  const sql=readFileSync(new URL('../migrations/20261018120000_play_revocation.sql',import.meta.url),'utf8');
  await db.exec(sql);await db.exec(sql);
  const hash='a'.repeat(64),token='b'.repeat(64);
  const record=h=>`select public.record_play_receipt('${h}','ksatolye_full_access','active',false,clock_timestamp()) as id`;
  await db.query(record(hash));
  await db.query(`select public.revoke_play_receipt('${hash}',clock_timestamp())`);
  assert.equal((await db.query(record(hash))).rows[0].id,null);
  assert.equal((await db.query('select access_state from public.play_receipts')).rows[0].access_state,'revoked');
  await db.query(`select public.revoke_play_receipt('${token}',clock_timestamp())`);
  assert.equal((await db.query(record(token))).rows[0].id,null);
  assert.equal((await db.query('select public.is_play_reconciliation_fresh() as fresh')).rows[0].fresh,false);
  await db.query('select public.mark_play_reconciled()');
  assert.equal((await db.query('select public.is_play_reconciliation_fresh() as fresh')).rows[0].fresh,true);
  for(const role of ['anon','authenticated']){
    await db.exec(`set role ${role}`);
    await assert.rejects(db.query('select * from public.play_voided_tokens'),/permission denied/);
    await assert.rejects(db.query('select public.mark_play_reconciled()'),/permission denied/);
    await assert.rejects(db.query(`select public.revoke_play_receipt('${hash}',now())`),/permission denied/);
    await db.exec('reset role');
  }
});

import {test} from 'node:test';
import assert from 'node:assert/strict';
import {PGlite} from '@electric-sql/pglite';
import {readFileSync} from 'node:fs';

test('only the server may mark authenticated test delivery, and repeats keep one row',async t=>{
  const db=new PGlite();t.after(()=>db.close());
  await db.exec('create role anon;create role authenticated;create role service_role bypassrls;grant usage on schema public to anon,authenticated,service_role;');
  const sql=readFileSync(new URL('../migrations/20261018160000_play_notification_health.sql',import.meta.url),'utf8');
  await db.exec(sql);await db.exec(sql);
  for(const role of ['anon','authenticated']){
    await db.exec(`set role ${role}`);
    await assert.rejects(db.query('select public.mark_play_notification_test()'),/permission denied/);
    await assert.rejects(db.query('select * from public.play_notification_health'),/permission denied/);
    await db.exec('reset role');
  }
  await db.exec('set role service_role;select public.mark_play_notification_test();select public.mark_play_notification_test();');
  const result=await db.query('select count(*)::int as count from public.play_notification_health where last_test_at <= clock_timestamp()');
  assert.equal(result.rows[0].count,1);
});

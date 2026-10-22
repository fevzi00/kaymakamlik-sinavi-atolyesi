import {test} from 'node:test';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {PGlite} from '@electric-sql/pglite';

test('scheduler credential hash is server-only and cannot be changed by the function role',async t=>{
  const db=new PGlite();t.after(()=>db.close());
  await db.exec('create role anon;create role authenticated;create role service_role bypassrls;grant usage on schema public to anon,authenticated,service_role;');
  const sql=readFileSync(new URL('../migrations/20261018150000_play_reconcile_auth.sql',import.meta.url),'utf8');
  await db.exec(sql);await db.exec(sql);
  await db.exec(`insert into public.play_reconcile_auth values(true,'${'a'.repeat(64)}');set role service_role;`);
  assert.equal((await db.query(`select public.is_play_reconcile_authorized('${'a'.repeat(64)}') as ok`)).rows[0].ok,true);
  assert.equal((await db.query(`select public.is_play_reconcile_authorized('${'b'.repeat(64)}') as ok`)).rows[0].ok,false);
  await assert.rejects(db.exec('delete from public.play_reconcile_auth'),/permission denied/);
  await db.exec('reset role');
  for(const role of ['anon','authenticated']){
    await db.exec(`set role ${role}`);
    await assert.rejects(db.query('select * from public.play_reconcile_auth'),/permission denied/);
    await assert.rejects(db.query("select public.is_play_reconcile_authorized('x')"),/permission denied/);
    await db.exec('reset role');
  }
});

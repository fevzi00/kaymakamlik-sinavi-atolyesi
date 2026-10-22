import {test} from 'node:test';
import assert from 'node:assert/strict';
import {readFile} from 'node:fs/promises';
import {PGlite} from '@electric-sql/pglite';

// In-memory PostgreSQL WASM, never connects to the user's Supabase project.
test('purchase migrations enforce ownership, RLS, privilege boundaries and rate limits', async t => {
  const db = new PGlite();
  t.after(() => db.close());
  const alice = '11111111-1111-4111-8111-111111111111';
  const bob = '22222222-2222-4222-8222-222222222222';
  const aToken = 'a'.repeat(64), bToken = 'b'.repeat(64);
  await db.exec(`
    create role anon;
    create role authenticated;
    create role service_role bypassrls;
    create schema auth;
    create table auth.users(id uuid primary key);
    create function auth.uid() returns uuid language sql stable as
      $$ select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
    grant usage on schema auth, public to anon, authenticated, service_role;
    insert into auth.users values ('${alice}'), ('${bob}');
  `);
  for (const file of ['20261017120000_play_purchase_access.sql', '20261017150000_play_verification_rpc.sql']) {
    await db.exec(await readFile(new URL(`../migrations/${file}`, import.meta.url), 'utf8'));
  }
  async function asRole(role, owner, action) {
    assert.ok(['anon', 'authenticated', 'service_role'].includes(role));
    await db.exec(`set role ${role}`);
    try {
      await db.query("select set_config('request.jwt.claim.sub', $1, false)", [owner]);
      return await action();
    } finally { await db.exec('reset role'); }
  }
  const record = async (hash, owner, state = 'active', at = '2026-10-17T10:00:00Z', isTest = true) => {
    const response = await db.query('select public.record_play_purchase_access($1,$2,$3,$4,$5,$6) as id',
      [hash, owner, 'kaymakam_full_access', state, isTest, at]);
    return response.rows[0].id;
  };
  await t.test('server retry is idempotent and cannot transfer token owner or test status', async () => {
    await asRole('service_role', '', async () => {
      const id = await record(aToken, alice);
      assert.equal(await record(aToken, alice), id);
      await assert.rejects(record(aToken, bob), /verification_conflict/);
      await assert.rejects(record(aToken, alice, 'active', '2026-10-17T10:00:00Z', false), /verification_conflict/);
      await record(bToken, bob);
    });
  });
  await t.test('authenticated reader sees only own allowed columns, not tokens or another user', async () => {
    await asRole('authenticated', alice, async () => {
      const result = await db.query('select user_id, access_state, transaction_id from public.play_purchase_access');
      assert.equal(result.rows.length, 1); assert.equal(result.rows[0].user_id, alice);
      await assert.rejects(db.query('select token_sha256 from public.play_purchase_access'), /permission denied/);
      assert.equal((await db.query('select user_id from public.play_purchase_access where user_id = $1', [bob])).rows.length, 0);
    });
  });
  await t.test('clients cannot write, invoke server RPCs or read rate limits; anon cannot read entitlements', async () => {
    await asRole('authenticated', alice, async () => {
      await assert.rejects(record(aToken, alice), /permission denied/);
      await assert.rejects(db.query('select public.take_play_verification_slot($1)', [alice]), /permission denied/);
      await assert.rejects(db.query("update public.play_purchase_access set access_state = 'active'"), /permission denied/);
      await assert.rejects(db.query('delete from public.play_purchase_access'), /permission denied/);
      await assert.rejects(db.query('select * from public.play_verification_rate'), /permission denied/);
    });
    await asRole('anon', '', async () => {
      await assert.rejects(db.query('select user_id from public.play_purchase_access'), /permission denied/);
      await assert.rejects(record(aToken, alice), /permission denied/);
    });
  });
  await t.test('an older verification cannot overwrite a newer revocation', async () => {
    await asRole('service_role', '', async () => {
      await record(aToken, alice, 'revoked', '2026-10-17T10:01:00Z');
      await assert.rejects(record(aToken, alice, 'active'), /verification_conflict/);
      const result = await db.query('select access_state from public.play_purchase_access where token_sha256 = $1', [aToken]);
      assert.equal(result.rows[0].access_state, 'revoked');
    });
  });
  await t.test('rate limiter allows 30 per user per minute and resets without growing history', async () => {
    await asRole('service_role', '', async () => {
      const take = async id => (await db.query('select public.take_play_verification_slot($1) as ok', [id])).rows[0].ok;
      for (let i = 0; i < 30; i++) assert.equal(await take(alice), true);
      assert.equal(await take(alice), false); assert.equal(await take(bob), true);
      await db.query("update public.play_verification_rate set window_start = clock_timestamp() - interval '2 minutes' where user_id = $1", [alice]);
      assert.equal(await take(alice), true);
      assert.equal((await db.query('select * from public.play_verification_rate')).rows.length, 2);
    });
  });
});

import {test} from 'node:test';
import assert from 'node:assert/strict';
import {PGlite} from '@electric-sql/pglite';
import {buildPlayBackendSql} from '../../scripts/prepare-play-backend.mjs';
import {readFileSync} from 'node:fs';

const hash = 'a'.repeat(64);
test('store ID upgrade preserves legacy receipts and cannot transfer tokens across products', async t => {
  const db = new PGlite(); t.after(() => db.close());
  await db.exec(`create role anon; create role authenticated; create role service_role bypassrls;
    grant usage on schema public to anon,authenticated,service_role;`);
  await db.exec(readFileSync(new URL('../migrations/20261017200000_accountless_play_receipts.sql', import.meta.url), 'utf8'));
  const {sql, fingerprint} = buildPlayBackendSql();
  await db.exec(`create schema billing_installation;
    create table billing_installation.versions(name text primary key,fingerprint text not null,installed_at timestamptz default now());
    insert into billing_installation.versions(name,fingerprint) values('play-accountless-v1','${fingerprint}');`);
  const original = (await db.query(`select public.record_play_receipt('${hash}','kaymakam_full_access','active',true,'2026-10-17T00:00:00Z') as id`)).rows[0].id;
  await db.exec(sql);
  assert.deepEqual((await db.query('select product_id,transaction_id from public.play_receipts')).rows[0], {
    product_id: 'kaymakam_full_access', transaction_id: original,
  });
  await assert.rejects(db.query(record()), /verification_conflict/);
  await db.query(`select public.record_play_receipt('${'b'.repeat(64)}','ksatolye_full_access','active',true,'2026-10-17T00:00:00Z')`);
  await assert.rejects(db.query(`select public.record_play_receipt('${'c'.repeat(64)}','foreign','active',true,'2026-10-17T00:00:00Z')`), /check constraint/);
  await db.exec(sql);
  assert.equal((await db.query('select count(*)::int as n from public.play_receipts')).rows[0].n, 2);
});
async function database(t) {
  const db = new PGlite(); t.after(() => db.close());
  await db.exec(`create role anon; create role authenticated; create role service_role bypassrls;
    grant usage on schema public to anon,authenticated,service_role;`);
  await db.exec(buildPlayBackendSql().sql);
  return db;
}
const record = (state = 'active', when = '2026-10-17T00:00:00Z', isTest = true) =>
  `select public.record_play_receipt('${hash}','ksatolye_full_access','${state}',${isTest},'${when}') as id`;

test('no auth schema/user required; reinstall/second device restores same transaction', async t => {
  const db = await database(t);
  await db.exec('set role service_role');
  const first = (await db.query(record())).rows[0].id;
  assert.equal((await db.query(record())).rows[0].id, first);
  assert.equal((await db.query(record('active', '2026-10-17T00:01:00Z'))).rows[0].id, first);
  assert.equal((await db.query('select count(*)::int as n from public.play_receipts')).rows[0].n, 1);
  await db.exec('reset role');
  assert.equal((await db.query("select to_regnamespace('auth') as ns")).rows[0].ns, null);
});

test('clients cannot read receipt hashes, write rights or call server RPCs', async t => {
  const db = await database(t);
  for (const role of ['anon', 'authenticated']) {
    await db.exec(`set role ${role}`);
    await assert.rejects(db.query('select token_sha256 from public.play_receipts'), /permission denied/);
    await assert.rejects(db.query(record()), /permission denied/);
    await assert.rejects(db.query(`select public.take_play_receipt_slot('${hash}')`), /permission denied/);
    await assert.rejects(db.exec('delete from public.play_receipts'), /permission denied/);
    await assert.rejects(db.query('select * from public.play_receipt_rate'), /permission denied/);
    await db.exec('reset role');
  }
  const rls = await db.query("select bool_and(relrowsecurity) as safe from pg_class where oid in ('public.play_receipts'::regclass,'public.play_receipt_rate'::regclass)");
  assert.equal(rls.rows[0].safe, true);
});

test('revocation cannot be overwritten by stale verification; test/live conflict fails', async t => {
  const db = await database(t);
  await db.exec('set role service_role');
  await db.query(record());
  await db.query(record('revoked', '2026-10-17T00:02:00Z'));
  await assert.rejects(db.query(record('active', '2026-10-17T00:01:00Z')), /verification_conflict/);
  await assert.rejects(db.query(record('active', '2026-10-17T00:03:00Z', false)), /verification_conflict/);
  assert.equal((await db.query('select access_state from public.play_receipts')).rows[0].access_state, 'revoked');
  await assert.rejects(db.query(record('active', '2099-01-01T00:00:00Z')), /invalid_verification/);
});

test('per-token and global throttles reject excess requests and expired windows reset', async t => {
  const db = await database(t);
  await db.exec('set role service_role');
  const take = value => db.query('select public.take_play_receipt_slot($1) as ok', [value]);
  assert.equal((await take('invalid')).rows[0].ok, false);
  for (let i = 0; i < 10; i++) assert.equal((await take(hash)).rows[0].ok, true);
  assert.equal((await take(hash)).rows[0].ok, false);
  await db.exec("update public.play_receipt_rate set window_start=clock_timestamp()-interval '2 minutes'");
  assert.equal((await take(hash)).rows[0].ok, true);
  await db.exec("update public.play_receipt_rate set requests=300 where bucket='global'");
  assert.equal((await take('b'.repeat(64))).rows[0].ok, false);
});

test('legacy billing objects and installation ledger stay untouched', async t => {
  const db = new PGlite(); t.after(() => db.close());
  await db.exec(`create role anon; create role authenticated; create role service_role bypassrls;
    create schema billing_installation;
    create table billing_installation.versions(name text primary key,fingerprint text not null,installed_at timestamptz default now());
    insert into billing_installation.versions(name,fingerprint) values('play-v1','legacy-fingerprint');
    create table public.play_purchase_access(id int); insert into public.play_purchase_access values(42);`);
  await db.exec(buildPlayBackendSql().sql);
  assert.equal((await db.query("select fingerprint from billing_installation.versions where name='play-v1'")).rows[0].fingerprint, 'legacy-fingerprint');
  assert.equal((await db.query('select id from public.play_purchase_access')).rows[0].id, 42);
});

import {test} from 'node:test';
import assert from 'node:assert/strict';
import {PGlite} from '@electric-sql/pglite';
import {buildPlayBackendSql} from '../../scripts/prepare-play-backend.mjs';

async function createDatabase(t) {
  const db = new PGlite(); t.after(() => db.close());
  await db.exec(`create role anon; create role authenticated; create role service_role bypassrls;
    grant usage on schema public to anon, authenticated, service_role;`);
  return db;
}
test('installer is atomic, repeatable and preserves existing purchase records', async t => {
  const db = await createDatabase(t);
  const {sql, fingerprint} = buildPlayBackendSql();
  await db.exec(sql);
  await db.exec(`insert into public.play_receipts(token_sha256,package_name,product_id,access_state,is_test,verified_at)
    values ('${'a'.repeat(64)}','com.serenaedtech.kaymakam','kaymakam_full_access','active',true,now());`);
  await db.exec(sql);
  assert.equal((await db.query('select count(*)::int as count from public.play_receipts')).rows[0].count, 1);
  assert.equal((await db.query('select fingerprint from billing_installation.versions')).rows[0].fingerprint, fingerprint);
});
test('untracked objects stop installation without changing them', async t => {
  const db = await createDatabase(t);
  await db.exec('create table public.play_receipts (id integer); insert into public.play_receipts values (7);');
  await assert.rejects(db.exec(buildPlayBackendSql().sql), /existing_untracked_billing_objects_need_review/);
  await db.exec('rollback');
  assert.equal((await db.query('select id from public.play_receipts')).rows[0].id, 7);
  assert.equal((await db.query("select to_regnamespace('billing_installation') as schema")).rows[0].schema, null);
});
test('changed migration fingerprint and unsafe permissions require review', async t => {
  const db = await createDatabase(t); const {sql} = buildPlayBackendSql();
  await db.exec(sql);
  await db.exec("grant select(token_sha256) on public.play_receipts to authenticated");
  await assert.rejects(db.exec(sql), /billing_permissions_need_review/); await db.exec('rollback');
  await db.exec("revoke select(token_sha256) on public.play_receipts from authenticated; update billing_installation.versions set fingerprint='changed'");
  await assert.rejects(db.exec(sql), /billing_installation_version_mismatch/); await db.exec('rollback');
});

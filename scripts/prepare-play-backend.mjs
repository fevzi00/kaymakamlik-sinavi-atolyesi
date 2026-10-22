// Install only the account-free receipt ledger; preserve legacy account tables.
// No connection, credentials or content/library mutations.
import {createHash} from 'node:crypto';
import {readFileSync, mkdirSync, writeFileSync} from 'node:fs';
import {fileURLToPath, pathToFileURL} from 'node:url';
import {resolve, dirname} from 'node:path';

const root = fileURLToPath(new URL('../', import.meta.url));
export const projectRef = 'hblatgplacvdaaokxiwr';
const names = ['20261017200000_accountless_play_receipts.sql'];
export function buildPlayBackendSql() {
  const migrations = names.map((name, i) => {
    const source = readFileSync(resolve(root, 'supabase/migrations', name), 'utf8').replaceAll('\r\n', '\n');
    const sql = source.replace(/^begin;\s*$/m, '').replace(/^commit;\s*$/m, '').trim();
    const delimiter = `$billing_migration_${i}$`;
    if (sql.includes(delimiter) || sql.includes('$billing_install$')) throw new Error('Unsafe SQL delimiter');
    return {name, sql, delimiter, hash: createHash('sha256').update(source).digest('hex')};
  });
  const fingerprint = createHash('sha256').update(migrations.map(m => `${m.name}:${m.hash}`).join('\n')).digest('hex');
  // Do not edit the previously installed base migration/fingerprint.
  const upgradeName = '20261017210000_play_store_product_id.sql';
  const upgradeSource = readFileSync(resolve(root, 'supabase/migrations', upgradeName), 'utf8').replaceAll('\r\n', '\n');
  const upgradeHash = createHash('sha256').update(upgradeSource).digest('hex');
  const upgradeSql = upgradeSource.replace(/^begin;\s*$/m, '').replace(/^commit;\s*$/m, '').trim();
  if (upgradeSql.includes('$billing_upgrade$') || upgradeSql.includes('$product_migration$')) throw new Error('Unsafe SQL delimiter');
  const revokeName = '20261018120000_play_revocation.sql';
  const revokeSource = readFileSync(resolve(root, 'supabase/migrations', revokeName), 'utf8').replaceAll('\r\n', '\n');
  const revokeHash = createHash('sha256').update(revokeSource).digest('hex');
  const revokeSql = revokeSource.replace(/^begin;\s*$/m, '').replace(/^commit;\s*$/m, '').trim();
  if (revokeSql.includes('$revocation_upgrade$') || revokeSql.includes('$revocation_migration$')) throw new Error('Unsafe SQL delimiter');
  const authName = '20261018150000_play_reconcile_auth.sql';
  const authSource = readFileSync(resolve(root, 'supabase/migrations', authName), 'utf8').replaceAll('\r\n', '\n');
  const authHash = createHash('sha256').update(authSource).digest('hex');
  const authSql = authSource.replace(/^begin;\s*$/m, '').replace(/^commit;\s*$/m, '').trim();
  if (authSql.includes('$scheduler_upgrade$') || authSql.includes('$scheduler_migration$')) throw new Error('Unsafe SQL delimiter');
  const healthName = '20261018160000_play_notification_health.sql';
  const healthSource = readFileSync(resolve(root, 'supabase/migrations', healthName), 'utf8').replaceAll('\r\n', '\n');
  const healthHash = createHash('sha256').update(healthSource).digest('hex');
  const healthSql = healthSource.replace(/^begin;\s*$/m, '').replace(/^commit;\s*$/m, '').trim();
  if (healthSql.includes('$notification_upgrade$') || healthSql.includes('$notification_migration$')) throw new Error('Unsafe SQL delimiter');
  const sql = `-- Kaymakam payment setup ONLY. Expected project: ${projectRef}.
-- Account-free receipt migration only; do not add legacy/admin migrations.
begin;
select pg_advisory_xact_lock(hashtext('com.serenaedtech.kaymakam:billing-install'));
create schema if not exists billing_installation;
revoke all on schema billing_installation from public, anon, authenticated;
create table if not exists billing_installation.versions (
  name text primary key, fingerprint text not null, installed_at timestamptz not null default now()
);
revoke all on billing_installation.versions from public, anon, authenticated;
do $billing_install$
begin
  if exists (select 1 from billing_installation.versions where name = 'play-accountless-v1') then
    if not exists (select 1 from billing_installation.versions where name = 'play-accountless-v1' and fingerprint = '${fingerprint}') then
      raise exception 'billing_installation_version_mismatch';
    end if;
  else
    if to_regclass('public.play_receipts') is not null or
       to_regclass('public.play_receipt_rate') is not null or
       to_regprocedure('public.record_play_receipt(text,text,text,boolean,timestamptz)') is not null or
       to_regprocedure('public.take_play_receipt_slot(text)') is not null then
      raise exception 'existing_untracked_billing_objects_need_review';
    end if;
${migrations.map(m => `    execute ${m.delimiter}\n${m.sql}\n${m.delimiter};`).join('\n')}
    insert into billing_installation.versions(name, fingerprint) values ('play-accountless-v1', '${fingerprint}');
  end if;
  if to_regclass('public.play_receipts') is null or to_regclass('public.play_receipt_rate') is null or
     to_regprocedure('public.record_play_receipt(text,text,text,boolean,timestamptz)') is null or
     to_regprocedure('public.take_play_receipt_slot(text)') is null then
    raise exception 'billing_schema_incomplete';
  end if;
  if not (select relrowsecurity from pg_class where oid = 'public.play_receipts'::regclass) or
     not (select relrowsecurity from pg_class where oid = 'public.play_receipt_rate'::regclass) or
     has_any_column_privilege('authenticated', 'public.play_receipts', 'SELECT,INSERT,UPDATE,REFERENCES') or
     has_any_column_privilege('anon', 'public.play_receipts', 'SELECT,INSERT,UPDATE,REFERENCES') or
     has_table_privilege('anon', 'public.play_receipt_rate', 'SELECT,INSERT,UPDATE,DELETE') or
     has_table_privilege('authenticated', 'public.play_receipt_rate', 'SELECT,INSERT,UPDATE,DELETE') or
     has_table_privilege('authenticated', 'public.play_receipts', 'DELETE,TRUNCATE,TRIGGER') or
     has_table_privilege('anon', 'public.play_receipts', 'DELETE,TRUNCATE,TRIGGER') or
     has_function_privilege('authenticated', 'public.take_play_receipt_slot(text)', 'EXECUTE') or
     has_function_privilege('anon', 'public.take_play_receipt_slot(text)', 'EXECUTE') or
     has_function_privilege('authenticated', 'public.record_play_receipt(text,text,text,boolean,timestamptz)', 'EXECUTE') or
     has_function_privilege('anon', 'public.record_play_receipt(text,text,text,boolean,timestamptz)', 'EXECUTE') or
     not has_function_privilege('service_role', 'public.record_play_receipt(text,text,text,boolean,timestamptz)', 'EXECUTE') then
    raise exception 'billing_permissions_need_review';
  end if;
end;
$billing_install$;
do $billing_upgrade$
begin
  if exists(select 1 from billing_installation.versions where name='play-product-id-v2') then
    if not exists(select 1 from billing_installation.versions where name='play-product-id-v2' and fingerprint='${upgradeHash}') then
      raise exception 'billing_product_version_mismatch';
    end if;
  else
    execute $product_migration$
${upgradeSql}
$product_migration$;
    insert into billing_installation.versions(name,fingerprint) values('play-product-id-v2','${upgradeHash}');
  end if;
end;
$billing_upgrade$;
do $revocation_upgrade$
begin
  if exists(select 1 from billing_installation.versions where name='play-revocation-v3') then
    if not exists(select 1 from billing_installation.versions where name='play-revocation-v3' and fingerprint='${revokeHash}') then
      raise exception 'billing_revocation_version_mismatch';
    end if;
  else
    execute $revocation_migration$
${revokeSql}
$revocation_migration$;
    insert into billing_installation.versions(name,fingerprint) values('play-revocation-v3','${revokeHash}');
  end if;
end;
$revocation_upgrade$;
do $scheduler_upgrade$
begin
  if exists(select 1 from billing_installation.versions where name='play-scheduler-auth-v4') then
    if not exists(select 1 from billing_installation.versions where name='play-scheduler-auth-v4' and fingerprint='${authHash}') then
      raise exception 'billing_scheduler_version_mismatch';
    end if;
  else
    execute $scheduler_migration$
${authSql}
$scheduler_migration$;
    insert into billing_installation.versions(name,fingerprint) values('play-scheduler-auth-v4','${authHash}');
  end if;
end;
$scheduler_upgrade$;
do $notification_upgrade$
begin
  if exists(select 1 from billing_installation.versions where name='play-notification-health-v5') then
    if not exists(select 1 from billing_installation.versions where name='play-notification-health-v5' and fingerprint='${healthHash}') then
      raise exception 'billing_notification_version_mismatch';
    end if;
  else
    execute $notification_migration$
${healthSql}
$notification_migration$;
    insert into billing_installation.versions(name,fingerprint) values('play-notification-health-v5','${healthHash}');
  end if;
end;
$notification_upgrade$;
select 'billing_schema_ready' as status, '${fingerprint}' as fingerprint;
commit;
`;
  return {sql, fingerprint, migrations: migrations.map(({name, hash}) => ({name, hash})), upgrades: [{name: upgradeName, hash: upgradeHash}, {name: revokeName, hash: revokeHash}, {name: authName, hash: authHash}, {name: healthName, hash: healthHash}]};
}

if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
  const target = resolve(root, '.local/play-backend/install.sql');
  const result = buildPlayBackendSql();
  mkdirSync(dirname(target), {recursive: true});
  writeFileSync(target, result.sql, 'utf8');
  process.stdout.write(JSON.stringify({projectRef, path: target, fingerprint: result.fingerprint}));
}

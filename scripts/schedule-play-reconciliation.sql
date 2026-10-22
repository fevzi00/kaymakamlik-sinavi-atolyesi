-- Run ONLY in hblatgplacvdaaokxiwr after the scheduler-auth migration and function.
-- No secret value is embedded in this source or in the stored cron command.
begin;
create extension if not exists pg_cron with schema pg_catalog;
-- Synchronous HTTPS avoids putting bearer credentials in pg_net queue tables.
create extension if not exists http with schema extensions;
do $$
declare scheduler_secret text;
begin
  perform pg_advisory_xact_lock(hashtext('kaymakam-play-scheduler-install'));
  select decrypted_secret into scheduler_secret from vault.decrypted_secrets where name='play_reconcile_secret';
  if scheduler_secret is null then
    scheduler_secret := encode(extensions.gen_random_bytes(32),'hex');
    perform vault.create_secret(scheduler_secret,'play_reconcile_secret','Kaymakam hourly voided-purchase check');
  end if;
  if scheduler_secret !~ '^[a-f0-9]{64}$' then
    raise exception 'existing_scheduler_secret_needs_review';
  end if;
  insert into public.play_reconcile_auth values(true,encode(extensions.digest(scheduler_secret,'sha256'),'hex'))
    on conflict(singleton) do update set secret_sha256=excluded.secret_sha256;
end;
$$;
create or replace function public.run_play_reconciliation()
returns jsonb language plpgsql security invoker set search_path='' as $$
declare response extensions.http_response; scheduler_secret text; result jsonb;
begin
  select decrypted_secret into strict scheduler_secret from vault.decrypted_secrets where name='play_reconcile_secret';
  perform extensions.http_set_curlopt('CURLOPT_TIMEOUT_MS','45000');
  perform extensions.http_set_curlopt('CURLOPT_CONNECTTIMEOUT_MS','10000');
  select * into response from extensions.http((
    'POST',
    'https://hblatgplacvdaaokxiwr.supabase.co/functions/v1/play-reconcile',
    array[extensions.http_header('Authorization','Bearer ' || scheduler_secret)],
    'application/json','{}'
  )::extensions.http_request);
  if response.status <> 200 then raise exception 'play_reconciliation_http_failed'; end if;
  result := response.content::jsonb;
  if result->>'status' is distinct from 'complete' then raise exception 'play_reconciliation_incomplete'; end if;
  return result;
end;
$$;
revoke all on function public.run_play_reconciliation() from public,anon,authenticated,service_role;
select cron.schedule(
  'kaymakam-play-reconcile-hourly',
  '17 * * * *',
  $job$
    select public.run_play_reconciliation();
  $job$
);
commit;
-- A non-200 HTTP reply fails this cron job; no token is stored in a queue.
-- Verify public.play_reconciliation_health.completed_at and cron.job_run_details.
-- Rollback only this job if needed: select cron.unschedule('kaymakam-play-reconcile-hourly');

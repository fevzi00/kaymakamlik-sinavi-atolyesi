-- No app accounts or Supabase Auth IDs. Legacy account-bound tables are kept
-- untouched; the current endpoint uses only this server-private receipt ledger.
begin;
create table public.play_receipts (
  token_sha256 text primary key check (token_sha256 ~ '^[a-f0-9]{64}$'),
  transaction_id uuid not null unique default gen_random_uuid(),
  package_name text not null check (package_name = 'com.serenaedtech.kaymakam'),
  product_id text not null check (product_id = 'kaymakam_full_access'),
  access_state text not null check (access_state in ('active', 'revoked')),
  verified_at timestamptz not null,
  is_test boolean not null
);
alter table public.play_receipts enable row level security;
revoke all on public.play_receipts from public, anon, authenticated;
grant select, insert, update, delete on public.play_receipts to service_role;
create function public.record_play_receipt(p_token_hash text, p_product_id text, p_state text,
  p_is_test boolean, p_verified_at timestamptz)
returns uuid language plpgsql security invoker set search_path = '' as $$
declare result_id uuid;
begin
  if p_verified_at is null or p_verified_at > clock_timestamp() + interval '1 minute' then
    raise exception 'invalid_verification';
  end if;
  insert into public.play_receipts as receipt(token_sha256,package_name,product_id,access_state,is_test,verified_at)
    values(p_token_hash,'com.serenaedtech.kaymakam',p_product_id,p_state,p_is_test,p_verified_at)
  on conflict(token_sha256) do update set access_state=excluded.access_state,verified_at=excluded.verified_at
    where receipt.product_id=excluded.product_id and receipt.is_test=excluded.is_test
      and receipt.verified_at <= excluded.verified_at
  returning transaction_id into result_id;
  if result_id is null then raise exception 'verification_conflict'; end if;
  return result_id;
end;
$$;
revoke all on function public.record_play_receipt(text,text,text,boolean,timestamptz) from public,anon,authenticated;
grant execute on function public.record_play_receipt(text,text,text,boolean,timestamptz) to service_role;

create table public.play_receipt_rate (
  bucket text primary key check (bucket = 'global' or bucket ~ '^[a-f0-9]{64}$'),
  window_start timestamptz not null,
  requests integer not null check(requests between 1 and 300)
);
alter table public.play_receipt_rate enable row level security;
revoke all on public.play_receipt_rate from public,anon,authenticated;
grant select,insert,update,delete on public.play_receipt_rate to service_role;
create function public.take_play_receipt_slot(p_token_hash text)
returns boolean language plpgsql security invoker set search_path = '' as $$
declare accepted integer;
begin
  if p_token_hash is null or p_token_hash !~ '^[a-f0-9]{64}$' then return false; end if;
  -- Global cap prevents random-token requests from bypassing per-token limits.
  insert into public.play_receipt_rate as rate values('global',clock_timestamp(),1)
  on conflict(bucket) do update set
    window_start=case when rate.window_start <= clock_timestamp()-interval '1 minute' then clock_timestamp() else rate.window_start end,
    requests=case when rate.window_start <= clock_timestamp()-interval '1 minute' then 1 else rate.requests+1 end
  where rate.window_start <= clock_timestamp()-interval '1 minute' or rate.requests < 300
  returning requests into accepted;
  if accepted is null then return false; end if;
  insert into public.play_receipt_rate as rate values(p_token_hash,clock_timestamp(),1)
  on conflict(bucket) do update set
    window_start=case when rate.window_start <= clock_timestamp()-interval '1 minute' then clock_timestamp() else rate.window_start end,
    requests=case when rate.window_start <= clock_timestamp()-interval '1 minute' then 1 else rate.requests+1 end
  where rate.window_start <= clock_timestamp()-interval '1 minute' or rate.requests < 10
  returning requests into accepted;
  -- Remove expired token buckets opportunistically; never store raw tokens/IPs.
  delete from public.play_receipt_rate where bucket <> 'global' and window_start < clock_timestamp()-interval '1 hour';
  return accepted is not null;
end;
$$;
revoke all on function public.take_play_receipt_slot(text) from public,anon,authenticated;
grant execute on function public.take_play_receipt_slot(text) to service_role;
commit;

-- Additive migration. No content, existing purchase or user-data deletion.
begin;
create table if not exists public.play_voided_tokens (
  token_sha256 text primary key check (token_sha256 ~ '^[a-f0-9]{64}$'),
  voided_at timestamptz not null
);
alter table public.play_voided_tokens enable row level security;
revoke all on public.play_voided_tokens from public,anon,authenticated;
grant select,insert,update on public.play_voided_tokens to service_role;
create table if not exists public.play_reconciliation_health (
  singleton boolean primary key default true check(singleton),
  completed_at timestamptz not null
);
alter table public.play_reconciliation_health enable row level security;
revoke all on public.play_reconciliation_health from public,anon,authenticated;
grant select,insert,update on public.play_reconciliation_health to service_role;

create or replace function public.is_play_token_voided(p_token_hash text)
returns boolean language sql security invoker set search_path='' as $$
  select exists(select 1 from public.play_voided_tokens where token_sha256=p_token_hash);
$$;
create or replace function public.revoke_play_receipt(p_token_hash text,p_voided_at timestamptz)
returns void language plpgsql security invoker set search_path='' as $$
begin
  if p_voided_at is null or p_voided_at > clock_timestamp()+interval '5 minutes' then raise exception 'invalid_void'; end if;
  perform pg_advisory_xact_lock(hashtext(p_token_hash));
  insert into public.play_voided_tokens values(p_token_hash,p_voided_at)
    on conflict(token_sha256) do update set voided_at=greatest(play_voided_tokens.voided_at,excluded.voided_at);
  update public.play_receipts set access_state='revoked', verified_at=clock_timestamp() where token_sha256=p_token_hash;
end;
$$;
-- Durable tombstones prevent late/replayed purchase events from regranting access.
create or replace function public.record_play_receipt(p_token_hash text,p_product_id text,p_state text,
  p_is_test boolean,p_verified_at timestamptz)
returns uuid language plpgsql security invoker set search_path='' as $$
declare result_id uuid;
begin
  if p_verified_at is null or p_verified_at > clock_timestamp()+interval '1 minute' then raise exception 'invalid_verification'; end if;
  perform pg_advisory_xact_lock(hashtext(p_token_hash));
  if p_state='active' and public.is_play_token_voided(p_token_hash) then return null; end if;
  insert into public.play_receipts as receipt(token_sha256,package_name,product_id,access_state,is_test,verified_at)
    values(p_token_hash,'com.serenaedtech.kaymakam',p_product_id,p_state,p_is_test,p_verified_at)
  on conflict(token_sha256) do update set access_state=excluded.access_state,verified_at=excluded.verified_at
    where receipt.product_id=excluded.product_id and receipt.is_test=excluded.is_test and receipt.verified_at<=excluded.verified_at
  returning transaction_id into result_id;
  if result_id is null then raise exception 'verification_conflict'; end if;
  return result_id;
end;
$$;
create or replace function public.mark_play_reconciled()
returns void language sql security invoker set search_path='' as $$
  insert into public.play_reconciliation_health values(true,clock_timestamp())
  on conflict(singleton) do update set completed_at=excluded.completed_at;
$$;
create or replace function public.is_play_reconciliation_fresh()
returns boolean language sql security invoker set search_path='' as $$
  select exists(select 1 from public.play_reconciliation_health where completed_at>clock_timestamp()-interval '24 hours');
$$;
revoke all on function public.is_play_token_voided(text),public.revoke_play_receipt(text,timestamptz),
  public.record_play_receipt(text,text,text,boolean,timestamptz),public.mark_play_reconciled(),public.is_play_reconciliation_fresh()
  from public,anon,authenticated;
grant execute on function public.is_play_token_voided(text),public.revoke_play_receipt(text,timestamptz),
  public.record_play_receipt(text,text,text,boolean,timestamptz),public.mark_play_reconciled(),public.is_play_reconciliation_fresh()
  to service_role;
commit;

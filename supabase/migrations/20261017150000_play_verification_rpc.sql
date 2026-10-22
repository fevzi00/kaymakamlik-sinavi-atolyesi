-- Local preparation only. Apply AFTER 20261017120000_play_purchase_access.sql.
begin;
alter table public.play_purchase_access add column transaction_id uuid not null default gen_random_uuid();
create unique index play_purchase_transaction_idx on public.play_purchase_access(transaction_id);
grant select (transaction_id) on public.play_purchase_access to authenticated;

-- Only the backend can write a Google-verified result. A token's original owner
-- and product cannot change, even after revocation or concurrent requests.
create function public.record_play_purchase_access(
  p_token_hash text, p_user_id uuid, p_product_id text, p_state text,
  p_is_test boolean, p_verified_at timestamptz
) returns uuid language plpgsql security invoker set search_path = '' as $$
declare result_id uuid;
begin
  if p_product_id is distinct from 'kaymakam_full_access' or
     p_verified_at is null or p_verified_at > clock_timestamp() + interval '1 minute' then
    raise exception 'invalid_verification';
  end if;
  insert into public.play_purchase_access as existing
    (token_sha256, user_id, package_name, product_id, access_state, is_test, verified_at)
    values (p_token_hash, p_user_id, 'com.serenaedtech.kaymakam', p_product_id, p_state, p_is_test, p_verified_at)
  on conflict (token_sha256) do update set
    access_state = excluded.access_state, verified_at = excluded.verified_at
  where existing.user_id = excluded.user_id and existing.product_id = excluded.product_id
    and existing.is_test = excluded.is_test and existing.verified_at <= excluded.verified_at
  returning transaction_id into result_id;
  if result_id is null then raise exception 'verification_conflict'; end if;
  return result_id;
end;
$$;
revoke all on function public.record_play_purchase_access(text, uuid, text, text, boolean, timestamptz) from public, anon, authenticated;
grant execute on function public.record_play_purchase_access(text, uuid, text, text, boolean, timestamptz) to service_role;

create table public.play_verification_rate (
  user_id uuid primary key references auth.users(id) on delete cascade,
  window_start timestamptz not null,
  requests integer not null check (requests between 1 and 30)
);
alter table public.play_verification_rate enable row level security;
revoke all on public.play_verification_rate from public, anon, authenticated;
grant select, insert, update, delete on public.play_verification_rate to service_role;
create function public.take_play_verification_slot(p_user_id uuid)
returns boolean language plpgsql security invoker set search_path = '' as $$
declare accepted integer;
begin
  insert into public.play_verification_rate as rate values (p_user_id, clock_timestamp(), 1)
  on conflict (user_id) do update set
    window_start = case when rate.window_start <= clock_timestamp() - interval '1 minute' then clock_timestamp() else rate.window_start end,
    requests = case when rate.window_start <= clock_timestamp() - interval '1 minute' then 1 else rate.requests + 1 end
  where rate.window_start <= clock_timestamp() - interval '1 minute' or rate.requests < 30
  returning requests into accepted;
  return accepted is not null;
end;
$$;
revoke all on function public.take_play_verification_slot(uuid) from public, anon, authenticated;
grant execute on function public.take_play_verification_slot(uuid) to service_role;
commit;

-- Server-only hash of the scheduler credential. Raw secret stays in Vault.
begin;
create table if not exists public.play_reconcile_auth (
  singleton boolean primary key default true check(singleton),
  secret_sha256 text not null check(secret_sha256 ~ '^[a-f0-9]{64}$')
);
alter table public.play_reconcile_auth enable row level security;
revoke all on public.play_reconcile_auth from public,anon,authenticated,service_role;
grant select on public.play_reconcile_auth to service_role;
create or replace function public.is_play_reconcile_authorized(p_secret_hash text)
returns boolean language sql security invoker set search_path='' as $$
  select exists(select 1 from public.play_reconcile_auth where singleton and secret_sha256=p_secret_hash);
$$;
revoke all on function public.is_play_reconcile_authorized(text) from public,anon,authenticated;
grant execute on function public.is_play_reconcile_authorized(text) to service_role;
commit;

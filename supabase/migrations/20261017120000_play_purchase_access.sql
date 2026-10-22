-- Prepared locally, NOT applied to the remote project.
-- Independent of legacy content/admin migrations. No raw purchase tokens,
-- Google service credentials, prices supplied by clients, or local learner IDs.
begin;

create table public.play_purchase_access (
  token_sha256 text primary key check (token_sha256 ~ '^[a-f0-9]{64}$'),
  user_id uuid not null references auth.users(id) on delete cascade,
  package_name text not null check (package_name = 'com.serenaedtech.kaymakam'),
  product_id text not null check (length(product_id) between 1 and 200),
  access_state text not null check (access_state in ('active', 'revoked')),
  verified_at timestamptz not null default now(),
  is_test boolean not null default false
);
create index play_purchase_access_user_idx on public.play_purchase_access(user_id);

alter table public.play_purchase_access enable row level security;
revoke all on public.play_purchase_access from public, anon, authenticated;
-- Hash is server-only; a signed-in user can read only their access status.
grant select (user_id, package_name, product_id, access_state, verified_at, is_test)
  on public.play_purchase_access to authenticated;
grant select, insert, update, delete on public.play_purchase_access to service_role;

create policy play_purchase_read_own on public.play_purchase_access
for select to authenticated using ((select auth.uid()) = user_id);

-- Deliberately no client INSERT/UPDATE/DELETE policies or SECURITY DEFINER RPC.
-- Backend must verify Google state + account binding BEFORE writing, and never
-- change the owner of an existing token. No legacy entitlements are migrated.
comment on table public.play_purchase_access is
  'Server-verified Play access only. Mobile clients cannot grant themselves access.';
commit;

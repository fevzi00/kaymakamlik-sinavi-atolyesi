-- Delivery proof only: stores a timestamp, never the JWT or notification body.
begin;
create table if not exists public.play_notification_health (
  singleton boolean primary key default true check(singleton),
  last_test_at timestamptz not null
);
alter table public.play_notification_health enable row level security;
revoke all on public.play_notification_health from public,anon,authenticated;
grant select,insert,update on public.play_notification_health to service_role;
create or replace function public.mark_play_notification_test()
returns void language sql security invoker set search_path='' as $$
  insert into public.play_notification_health values(true,clock_timestamp())
  on conflict(singleton) do update set last_test_at=excluded.last_test_at;
$$;
revoke all on function public.mark_play_notification_test() from public,anon,authenticated;
grant execute on function public.mark_play_notification_test() to service_role;
commit;

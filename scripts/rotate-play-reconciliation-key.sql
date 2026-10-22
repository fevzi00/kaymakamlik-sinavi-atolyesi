-- Scoped maintenance: rotate only the Kaymakam scheduler key inside Vault.
-- No raw key leaves the database or appears in the SQL text/result.
begin;
do $$
declare key_id uuid; next_key text; previous_hash text;
begin
  perform pg_advisory_xact_lock(hashtext('kaymakam-play-scheduler-install'));
  select id into strict key_id from vault.secrets where name='play_reconcile_secret';
  select secret_sha256 into strict previous_hash from public.play_reconcile_auth where singleton;
  next_key := encode(extensions.gen_random_bytes(32),'hex');
  perform vault.update_secret(key_id,next_key);
  update public.play_reconcile_auth set secret_sha256=encode(extensions.digest(next_key,'sha256'),'hex') where singleton;
  if public.is_play_reconcile_authorized(previous_hash) then raise exception 'scheduler_key_rotation_failed'; end if;
end;
$$;
commit;

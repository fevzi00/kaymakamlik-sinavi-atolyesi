-- Actual immutable Play Console ID confirmed by the user's screenshot.
-- Keep old receipt rows/IDs intact; the current endpoint accepts only the new ID.
begin;
alter table public.play_receipts drop constraint play_receipts_product_id_check;
alter table public.play_receipts add constraint play_receipts_product_id_check
  check (product_id in ('kaymakam_full_access', 'ksatolye_full_access'));
commit;

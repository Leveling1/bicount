-- Planned payments: register every existing recurring plan for automatic
-- generation. PREPARED, NOT APPLIED. Review, then run once as a migration.
--
-- Why: bicount_wallet.generate_due_movements() only reads plans that are in
-- bicount_wallet.automatic_plans. The trigger register_automatic_plan fills that
-- table on INSERT only, so plans created before the trigger existed are absent.
-- If the app later switches one of them to execution_mode = 1 (for example the
-- "keep automatic" action of the confirmation sheet), no occurrence is ever
-- generated for it.
--
-- State audited on 2026-12-03: 47 plans, 24 registered, 23 unregistered, none of
-- the unregistered ones is automatic, so today nothing is lost. The gap only
-- opens when one of them is switched to automatic.
--
-- Safety:
-- - additive and idempotent (ON CONFLICT DO NOTHING), no row is changed or removed
-- - registering a manual plan has no effect: generate_due_movements() also
--   requires execution_mode = 1 and status = 0
-- - new plans are already registered by the existing insert trigger, which is
--   left untouched

begin;

insert into bicount_wallet.automatic_plans (recurring_transfert_id)
select r.recurring_transfert_id
from public.recurring_transfert r
on conflict (recurring_transfert_id) do nothing;

-- Expected result: 0 rows.
select r.recurring_transfert_id
from public.recurring_transfert r
where not exists (
  select 1
  from bicount_wallet.automatic_plans a
  where a.recurring_transfert_id = r.recurring_transfert_id
);

commit;

-- No rollback is provided on purpose: the registry has no effect on a manual or
-- inactive plan, and removing rows would silently stop automatic generation.

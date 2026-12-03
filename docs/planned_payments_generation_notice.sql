-- Planned payments: notify the user at the moment an automatic occurrence is
-- recorded. PREPARED, NOT APPLIED. Review the diff against the live function
-- (select pg_get_functiondef('bicount_wallet.generate_due_movements'::regproc))
-- before running, and apply planned_payments_fcm_locale.sql first.
--
-- Behavior: unchanged generation logic, plus one notification per generated
-- occurrence when the plan has reminder_enabled = true. The cron
-- `bicount-wallet-recurring` runs every five minutes, so the notice arrives at
-- most five minutes after the due time.
--
-- Safety:
-- - the notice is written in its own sub-block: if it fails, the occurrence is
--   still recorded and the plan still advances
-- - the category is `recurring_generated`. The trigger
--   prevent_stale_recurring_notification silently drops the categories
--   `recurring_reminder` and `recurring_due` whose expectedDate differs from the
--   plan's current next_due_date, which is always the case once an automatic plan
--   has advanced. A different category is not filtered by it
-- - the push is sent by the existing push_notifications trigger on insert, and
--   it is rolled back with the occurrence if the iteration fails
-- - the first occurrence created by the app itself is never notified: the plan
--   already holds a row for that date, so nothing is generated

begin;

-- Language of a user's notices. Falls back to French, the wording used so far,
-- when the app has not reported a language or the column is not there yet.
create or replace function bicount_wallet.recurring_notice_language(p_uid uuid)
returns text
language plpgsql
stable
set search_path to ''
as $function$
declare
  found_locale text;
begin
  begin
    select f.locale into found_locale
    from public.fcm_tokens f
    where f.user_uid = p_uid and f.locale is not null
    limit 1;
  exception when others then
    return 'fr';
  end;
  if found_locale is null or btrim(found_locale) = '' then
    return 'fr';
  end if;
  return case when lower(split_part(replace(found_locale, '_', '-'), '-', 1)) = 'fr'
    then 'fr' else 'en' end;
end;
$function$;

create or replace function bicount_wallet.generate_due_movements(p_limit integer default 100)
 returns integer
 language plpgsql
 set search_path to ''
as $function$
declare
  plan public.recurring_transfert%rowtype;
  quote public.exchange_rate_snapshots%rowtype;
  due_day date;
  advance_by interval;
  rate numeric;
  generated integer := 0;
  inserted integer;
  notice_lang text;
begin
  for plan in
    select r.* from public.recurring_transfert r
    join bicount_wallet.automatic_plans a using (recurring_transfert_id)
    where r.execution_mode = 1 and r.status = 0
      and isfinite(r.next_due_date) and r.next_due_date <= now()
      and (r.end_date is null or r.next_due_date <= r.end_date)
      and r.transaction_type in (2, 3, 4, 5)
      and r.frequency in (0, 1, 2, 3, 4, 5)
    order by r.last_generated_at nulls first, r.next_due_date, r.recurring_transfert_id
    limit least(500, greatest(1, p_limit))
    for update of r skip locked
  loop
    begin
      due_day := (plan.next_due_date at time zone 'UTC')::date;
      advance_by := case plan.frequency
        when 0 then interval '1 week'
        when 1 then interval '1 month'
        when 2 then interval '3 months'
        when 3 then interval '1 year'
        when 4 then interval '3 months'
        when 5 then interval '1 year'
      end;
      if exists (
        select from public.transactions t
        where (t.recurring_transfert_id = plan.recurring_transfert_id
               or t.origin_id = plan.recurring_transfert_id)
          and coalesce(t.recurring_occurrence_date,
             (t.origin_occurrence_date at time zone 'UTC')::date) = due_day
      ) then
        inserted := 0;
      else
        quote := null;
        rate := 1;
        if plan.currency <> 'CDF' then
          select * into quote from public.exchange_rate_snapshots s
            where s.currency_code = plan.currency and s.rate_date <= due_day
              and s.rate_to_cdf > 0
            order by s.rate_date desc, s.is_official desc, s.created_at desc, s.snapshot_id
            limit 1;
          if not found then continue; end if;
          rate := quote.rate_to_cdf;
        end if;
        insert into public.transactions (
          uid, name, type, sender_id, beneficiary_id, date, note, amount, currency,
          frequency, reference_currency_code, converted_amount, amount_cdf,
          rate_to_cdf, fx_rate_date, fx_snapshot_id, recurring_transfert_id,
          recurring_occurrence_date, origin_id, origin_occurrence_date, generation_mode
        ) values (
          plan.uid, plan.title, plan.transaction_type,
          coalesce(nullif(plan.sender_id, '')::uuid, plan.uid),
          coalesce(nullif(plan.beneficiary_id, '')::uuid, plan.uid),
          plan.next_due_date, plan.note, plan.amount, plan.currency,
          4, plan.currency, plan.amount, plan.amount * rate,
          rate, quote.rate_date, quote.snapshot_id, plan.recurring_transfert_id,
          due_day, plan.recurring_transfert_id, plan.next_due_date, 2
        );
        inserted := 1;

        -- Notice to the owner, only when they left notifications on. It never
        -- blocks the occurrence above.
        if plan.reminder_enabled then
          begin
            notice_lang := bicount_wallet.recurring_notice_language(plan.uid);
            insert into public.notifications (
              type_id, user_uid, category, title, body, route, payload
            ) values (
              1, plan.uid, 'recurring_generated',
              case notice_lang
                when 'fr' then 'Paiement planifié enregistré ✅'
                else 'Planned payment recorded ✅'
              end,
              case notice_lang
                when 'fr' then format('Votre paiement "%s" de %s %s a été enregistré.',
                  plan.title, trim_scale(plan.amount)::text, plan.currency)
                else format('Your payment "%s" of %s %s has been recorded.',
                  plan.title, trim_scale(plan.amount)::text, plan.currency)
              end,
              '/transaction',
              jsonb_build_object(
                'recurring_transfert_id', plan.recurring_transfert_id,
                'recurringFundingId', plan.recurring_transfert_id,
                'expectedDate', due_day::text,
                'amount', trim_scale(plan.amount)::text,
                'currency', plan.currency,
                'transaction_type', plan.transaction_type,
                'execution_mode', plan.execution_mode
              )
            );
          exception when others then
            raise warning 'Bicount automatic occurrence notice skipped (%).', sqlstate;
          end;
        end if;
      end if;
      update public.recurring_transfert set
        last_generated_at = case when inserted > 0 then now() else last_generated_at end,
        next_due_date = (plan.next_due_date at time zone 'UTC' + advance_by)
          at time zone 'UTC'
      where recurring_transfert_id = plan.recurring_transfert_id;
      generated := generated + inserted;
    exception when data_exception or integrity_constraint_violation then
      -- An invalid plan must neither advance its date nor block other plans.
      raise warning 'Bicount automatic occurrence skipped (%).', sqlstate;
    end;
  end loop;
  return generated;
end;
$function$;

commit;

-- Check after applying: the next generated occurrence must create one row in
-- public.notifications with category 'recurring_generated'.
--   select created_at, title, body, route from public.notifications
--   where category = 'recurring_generated' order by created_at desc limit 5;

# Backend Actions: Planned Payments

Audit made on 2026-12-03 against the connected Bicount Supabase project, read
only. Nothing described below has been applied. Four files are prepared next to
this memo.

## What the product needs

- every recurring type (subscription, salary, other expense, other income) lets
  the user choose between confirming each occurrence and automatic recording
- a subscription starts automatic, the others start manual
- every plan, automatic or not, can notify the user or not (`reminder_enabled`)
- a plan waiting for confirmation opens the Planned Payments page on its
  occurrence (`/recurring-fundings?recurringFundingId=...&expectedDate=...`)
- an automatic occurrence is recorded and notified at its due time

## What already works

- `recurring_transfert.execution_mode` (0 manual, 1 automatic) and
  `reminder_enabled` exist
- cron `bicount-wallet-recurring` (every 5 minutes) runs
  `bicount_wallet.generate_due_movements()`. It handles plans with
  `execution_mode = 1`, `status = 0` and `transaction_type in (2, 3, 4, 5)`
- it never duplicates an occurrence: it looks for a transaction of the same plan
  on the same occurrence date first, so the first row the app creates for an
  automatic plan is not generated twice
- cron `recurring_transfert_reminder` (09:00) notifies plans the day before

## Gaps and the prepared fixes

1. Plans created before the registry are not generated once switched to
   automatic. `bicount_wallet.automatic_plans` is filled by an INSERT trigger
   only: 24 of 47 plans are registered, the 23 others are all manual today.
   Fix: `docs/planned_payments_register_plans.sql` (idempotent backfill).
2. `process_recurring_transfert_notifications` mode `due` ignored
   `reminder_enabled`. Fixed in the proposed function.
3. The same function sent types 2 and 4 to `/subscriptions` without an id, so a
   planned expense waiting for confirmation never opened the page where it is
   confirmed. Fixed: the route follows the execution mode.
4. An automatic occurrence was never notified at generation time. The `due` cron
   runs once a day and the generator moves `next_due_date` forward within five
   minutes. Fix: `docs/planned_payments_generation_notice.sql` makes
   `generate_due_movements` insert a notification right after the occurrence,
   when `reminder_enabled` is true. The `due` mode of the function now handles
   only plans waiting for confirmation.
5. The trigger `prevent_stale_recurring_notification` silently drops the
   categories `recurring_reminder` and `recurring_due` whose `expectedDate`
   differs from the plan's `next_due_date`. A notice for an automatic plan that
   has already advanced would be lost, so it uses the category
   `recurring_generated`, which the guard does not filter.

## Order of application

1. `docs/planned_payments_fcm_locale.sql` (adds `fcm_tokens.locale`)
2. `docs/planned_payments_register_plans.sql` (safe at any time)
3. `docs/planned_payments_generation_notice.sql` (review the diff against the
   live `generate_due_movements` first)
4. deploy `docs/process_recurring_transfert_notifications.index.ts`
5. ship the app build that lets every type choose its mode and reports its
   language

The function tolerates a missing `locale` column, so steps 1 and 4 can be done in
either order. Running step 3 before the app ships is also safe.

## Known limits, not addressed

- the notification job has no duplicate guard if it is triggered twice on the
  same day; the cron runs it once a day
- the first occurrence of an automatic plan is created by the app at save time,
  so it has no backend notice
- `process_debt_notifications` is French only and can reuse
  `bicount_wallet.recurring_notice_language`

## Notification language

A push is plain text once it leaves the server, so the device does not translate
it. The server must write the text in the user's language.

- `docs/planned_payments_fcm_locale.sql` adds a nullable `fcm_tokens.locale`
- the function and the generator read it and write French or English; a user
  whose app has not reported a language yet keeps French, any other language
  falls back to English
- the app sends its language when it syncs the device token and whenever the
  user changes language

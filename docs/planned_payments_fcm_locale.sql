-- Planned payments: let the server write notifications in the user's language.
-- PREPARED, NOT APPLIED. Run before deploying the new notification function.
--
-- A push notification is plain text once it leaves the server, so the language
-- has to be chosen when the text is written. The app will report the language
-- it displays (for example 'fr' or 'en') on the device token row, which already
-- exists once per account.
--
-- Safety: additive and nullable. Existing rows stay NULL until the updated app
-- reports a language, and a NULL language keeps today's French wording.
--
-- Check before relying on it: the app already inserts and updates its own
-- fcm_tokens row, so the existing policies cover the new column. Verify with
--   select polname, polcmd from pg_policy where polrelid = 'public.fcm_tokens'::regclass;

alter table public.fcm_tokens
  add column if not exists locale text;

comment on column public.fcm_tokens.locale is
  'Language shown by the app on this device (fr, en). Used to localize push text.';

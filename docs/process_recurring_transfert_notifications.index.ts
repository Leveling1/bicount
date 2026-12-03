// PROPOSED version of the Edge Function `process_recurring_transfert_notifications`.
// PREPARED, NOT DEPLOYED. Replaces version 4. Keep verify_jwt = false and the
// CRON_SECRET check as they are. Review the diff against the live function
// before deploying (`supabase functions deploy process_recurring_transfert_notifications`).
//
// What changes compared to version 4:
// 1. mode=due now honors reminder_enabled. Before, a plan with reminders turned
//    off still received the "due today" notification.
// 2. mode=due only handles plans waiting for confirmation. An automatic plan
//    is notified by generate_due_movements() the moment its occurrence is
//    recorded (category recurring_generated, see
//    planned_payments_generation_notice.sql). It cannot be handled here: the
//    trigger prevent_stale_recurring_notification drops any recurring_due
//    notification whose expectedDate differs from the plan's next_due_date, and
//    an automatic plan has already advanced by then.
// 3. The route depends on the execution mode, so a plan waiting for
//    confirmation opens the Planned Payments page on its occurrence.
// 4. The wording tells the user whether they must confirm or whether Bicount
//    records the payment by itself.
// 5. The text follows the language the user chose in the app. A push is plain
//    text once it leaves the server: the device does not translate it. The app
//    reports its language in fcm_tokens.locale (see
//    planned_payments_fcm_locale.sql). A user whose app has not reported a
//    language yet keeps receiving French, as before. Any other reported
//    language than French falls back to English.
//
// Transaction types (aligned with lib/core/constants/transaction_types.dart):
// 2 = subscription, 3 = salary, 4 = other recurring expense,
// 5 = other recurring income.
// Execution modes: 0 = manual confirmation, 1 = backend automatic.

import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "jsr:@supabase/supabase-js@2";

const MANUAL = 0;
const AUTOMATIC = 1;

function isoDay(value: string | Date): string {
  return new Date(value).toISOString().split("T")[0];
}

function routeFor(plan: Record<string, any>, expectedDate: string): string {
  const type = plan.transaction_type as number;
  const needsConfirmation =
    plan.execution_mode === MANUAL && [2, 3, 4, 5].includes(type);

  if (needsConfirmation || type === 3) {
    return `/recurring-fundings?recurringFundingId=${plan.recurring_transfert_id}&expectedDate=${expectedDate}`;
  }
  if (type === 5) return "/recurring-incomes";
  return "/subscriptions";
}

type Lang = "fr" | "en";
const DEFAULT_LANG: Lang = "fr";

function normalizeLang(locale: unknown): Lang | null {
  if (typeof locale !== "string" || locale.trim() === "") return null;
  return locale.trim().toLowerCase().split(/[-_]/)[0] === "fr" ? "fr" : "en";
}

// Language of each user, read from the device token row. The lookup never
// blocks a notification: on any error every user simply gets DEFAULT_LANG.
async function languagesByUser(
  supabase: ReturnType<typeof createClient>,
  uids: string[],
): Promise<Map<string, Lang>> {
  const languages = new Map<string, Lang>();
  if (uids.length === 0) return languages;

  const { data, error } = await supabase
    .from("fcm_tokens")
    .select("user_uid, locale")
    .in("user_uid", uids);
  if (error) {
    console.warn("Language lookup failed, using default:", error.message);
    return languages;
  }
  for (const row of data ?? []) {
    const lang = normalizeLang(row.locale);
    if (lang) languages.set(row.user_uid, lang);
  }
  return languages;
}

const titles = {
  reminder: { fr: "Rappel paiement planifié 🔔", en: "Planned payment reminder 🔔" },
  due: { fr: "Paiement planifié du jour 💸", en: "Planned payment today 💸" },
};

function reminderBody(plan: Record<string, any>, lang: Lang): string {
  const amount = `${plan.amount} ${plan.currency}`;
  const automatic = plan.execution_mode === AUTOMATIC;
  if (lang === "fr") {
    return automatic
      ? `Votre paiement "${plan.title}" de ${amount} sera enregistré automatiquement demain.`
      : `Votre paiement "${plan.title}" de ${amount} est prévu demain. Pensez à le confirmer.`;
  }
  return automatic
    ? `Your payment "${plan.title}" of ${amount} will be recorded automatically tomorrow.`
    : `Your payment "${plan.title}" of ${amount} is planned for tomorrow. Remember to confirm it.`;
}

function dueBody(plan: Record<string, any>, lang: Lang): string {
  const amount = `${plan.amount} ${plan.currency}`;
  return lang === "fr"
    ? `Votre paiement "${plan.title}" de ${amount} est dû aujourd'hui. Confirmez-le pour le compter.`
    : `Your payment "${plan.title}" of ${amount} is due today. Confirm it to count it.`;
}

Deno.serve(async (req: Request) => {
  const cronSecret = Deno.env.get("CRON_SECRET");
  if (cronSecret) {
    const authHeader = req.headers.get("Authorization") ?? "";
    const provided = authHeader.replace("Bearer ", "").trim();
    if (provided !== cronSecret) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: { "Content-Type": "application/json" },
      });
    }
  }

  const url = new URL(req.url);
  const mode = url.searchParams.get("mode");

  if (mode !== "reminder" && mode !== "due") {
    return new Response(
      JSON.stringify({ error: "Paramètre mode invalide. Utiliser 'reminder' ou 'due'." }),
      { status: 400, headers: { "Content-Type": "application/json" } },
    );
  }

  const supabase = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
  );

  const now = new Date();
  const targetDate = new Date(now);
  if (mode === "reminder") targetDate.setDate(targetDate.getDate() + 1);

  const targetDay = targetDate.toISOString().split("T")[0];
  const windowStart = `${targetDay}T00:00:00.000Z`;
  const windowEnd = `${targetDay}T23:59:59.999Z`;

  // Both modes only notify the plans whose owner left reminders on.
  let query = supabase
    .from("recurring_transfert")
    .select("*")
    .eq("status", 0)
    .eq("reminder_enabled", true);

  if (mode === "reminder") {
    // Day before: the plan has not been generated yet, so next_due_date is
    // still tomorrow for manual and automatic plans alike.
    query = query.gte("next_due_date", windowStart).lte("next_due_date", windowEnd);
  } else {
    // Due day: only plans waiting for confirmation, due today.
    query = query
      .eq("execution_mode", MANUAL)
      .gte("next_due_date", windowStart)
      .lte("next_due_date", windowEnd);
  }

  const { data: transferts, error } = await query;

  if (error) {
    console.error("Fetch error:", error.message);
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500,
      headers: { "Content-Type": "application/json" },
    });
  }

  if (!transferts || transferts.length === 0) {
    return new Response(
      JSON.stringify({ processed: 0, mode, message: `Aucun recurring_transfert dû pour le mode '${mode}'` }),
      { status: 200, headers: { "Content-Type": "application/json" } },
    );
  }

  const languages = await languagesByUser(
    supabase,
    [...new Set(transferts.map((t) => t.uid as string))],
  );
  const results: { id: string; uid: string; success: boolean; error?: string }[] = [];

  for (const t of transferts) {
    try {
      const expectedDate = isoDay(t.next_due_date);

      const lang = languages.get(t.uid) ?? DEFAULT_LANG;
      const { error: insertError } = await supabase.from("notifications").insert({
        type_id: 1,
        user_uid: t.uid,
        category: mode === "reminder" ? "recurring_reminder" : "recurring_due",
        title: titles[mode][lang],
        body: mode === "reminder" ? reminderBody(t, lang) : dueBody(t, lang),
        route: routeFor(t, expectedDate),
        payload: {
          recurring_transfert_id: t.recurring_transfert_id,
          recurringFundingId: t.recurring_transfert_id,
          expectedDate,
          amount: String(t.amount),
          currency: t.currency,
          next_due_date: t.next_due_date,
          transaction_type: t.transaction_type,
          execution_mode: t.execution_mode,
        },
      });

      if (insertError) throw new Error(insertError.message);
      results.push({ id: t.recurring_transfert_id, uid: t.uid, success: true });
    } catch (err: any) {
      console.error(`Erreur pour ${t.recurring_transfert_id}:`, err.message);
      results.push({ id: t.recurring_transfert_id, uid: t.uid, success: false, error: err.message });
    }
  }

  const processed = results.filter((r) => r.success).length;
  const failed = results.filter((r) => !r.success).length;
  console.log(`[${mode}] Processed ${processed} | Failed ${failed} | Total ${transferts.length}`);

  return new Response(
    JSON.stringify({ mode, processed, failed, total: transferts.length, results }),
    { status: 200, headers: { "Content-Type": "application/json" } },
  );
});

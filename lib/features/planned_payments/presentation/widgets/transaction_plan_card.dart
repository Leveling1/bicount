import 'package:bicount/core/animations/bicount_pressable.dart';
import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:bicount/core/themes/app_dimens.dart';
import 'package:bicount/core/utils/date_format_utils.dart';
import 'package:bicount/core/utils/number_format_utils.dart';
import 'package:bicount/features/planned_payments/domain/entities/transaction_plan_summary_entity.dart';
import 'package:bicount/features/planned_payments/presentation/widgets/transaction_status_badge.dart';
import 'package:flutter/material.dart';

class TransactionPlanCard extends StatelessWidget {
  const TransactionPlanCard({
    super.key,
    required this.plan,
    required this.currencyCode,
    this.onTap,
  });

  final TransactionPlanSummaryEntity plan;
  final String currencyCode;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final recurringTransfert = plan.recurringTransfert;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.spacingMedium),
      child: BicountPressable(
        onTap: onTap,
        color: Theme.of(context).cardColor,
        customBorder: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(AppDimens.borderRadiusLarge),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      recurringTransfert.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: AppDimens.spacingSmall),
                  TransactionStatusBadge(
                    label: plan.requiresConfirmation
                        ? context.l10n.salaryModeConfirm
                        : context.l10n.salaryModeAutomatic,
                    color: Theme.of(context).primaryColor,
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.spacingSmall),
              Text(
                NumberFormatUtils.formatCurrency(
                  recurringTransfert.amount,
                  currencyCode: recurringTransfert.currency,
                ),
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppDimens.spacingSmall),
              Wrap(
                spacing: AppDimens.spacingSmall,
                runSpacing: AppDimens.spacingSmall,
                children: [
                  Text(
                    context.l10n.salaryNextPaydayValue(
                      plan.nextExpectedDate == null
                          ? '-'
                          : formatDateWithoutYear(plan.nextExpectedDate!),
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (plan.requiresConfirmation)
                    Text(
                      context.l10n.salaryReminderStatusValue(
                        plan.remindersEnabled
                            ? context.l10n.statusActive
                            : context.l10n.statusInactive,
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  if (plan.requiresConfirmation && plan.totalAttentionCount > 0)
                    Text(
                      context.l10n.salaryArrearsValue(
                        NumberFormatUtils.compactCurrency(
                          plan.outstandingReferenceAmount,
                          currencyCode: currencyCode,
                        ),
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

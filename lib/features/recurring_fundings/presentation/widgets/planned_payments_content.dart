import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:bicount/core/services/open_occurrence_sheet.dart';
import 'package:bicount/core/themes/app_dimens.dart';
import 'package:bicount/features/main/domain/entities/main_entity.dart';
import 'package:bicount/features/planned_payments/presentation/helpers/show_occurrence_transaction_details.dart';
import 'package:bicount/features/recurring_fundings/domain/entities/recurring_plan_scope.dart';
import 'package:bicount/features/recurring_fundings/presentation/widgets/recurring_plan_detail_sheet.dart';
import 'package:bicount/features/planned_payments/domain/entities/transaction_dashboard_entity.dart';
import 'package:bicount/features/planned_payments/presentation/widgets/transaction_confirmation_card.dart';
import 'package:bicount/features/planned_payments/presentation/widgets/transaction_occurrence_card.dart';
import 'package:bicount/features/planned_payments/presentation/widgets/transaction_overview_metrics.dart';
import 'package:bicount/features/planned_payments/presentation/widgets/transaction_plan_card.dart';
import 'package:flutter/material.dart';

/// Overview, pending confirmations, plans and history of one kind of planned
/// payment: salaries or planned expenses.
class PlannedPaymentsContent extends StatelessWidget {
  const PlannedPaymentsContent({
    super.key,
    required this.dashboard,
    required this.currencyCode,
    required this.isExpense,
    required this.data,
  });

  final TransactionDashboardEntity dashboard;
  final String currencyCode;
  final bool isExpense;
  final MainEntity data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TransactionOverviewMetrics(
          dashboard: dashboard,
          currencyCode: currencyCode,
          plansLabel: isExpense ? l10n.plannedExpensePlansTitle : null,
        ),
        if (dashboard.attentionOccurrences.isNotEmpty) ...[
          const SizedBox(height: AppDimens.spacingLarge),
          Text(l10n.salaryAttentionSectionTitle, style: titleStyle),
          const SizedBox(height: AppDimens.spacingSmall),
          ...dashboard.attentionOccurrences.map(
            (occurrence) => TransactionConfirmationCard(
              occurrence: occurrence,
              onTap: () => openOccurrenceSheet(context, occurrence),
            ),
          ),
        ],
        const SizedBox(height: AppDimens.spacingLarge),
        Text(
          isExpense ? l10n.plannedExpensePlansTitle : l10n.salaryPlansTitle,
          style: titleStyle,
        ),
        const SizedBox(height: AppDimens.spacingSmall),
        ...dashboard.plans.map(
          (plan) => TransactionPlanCard(
            plan: plan,
            currencyCode: currencyCode,
            onTap: () => showRecurringPlanDetailSheet(
              context,
              scope: isExpense
                  ? RecurringPlanScope.charge
                  : RecurringPlanScope.income,
              recurringTransfertId:
                  plan.recurringTransfert.recurringTransfertId ?? '',
            ),
          ),
        ),
        if (dashboard.recentReceivedOccurrences.isNotEmpty) ...[
          const SizedBox(height: AppDimens.spacingLarge),
          Text(
            isExpense
                ? l10n.plannedExpenseRecentTitle
                : l10n.salaryRecentPaymentsTitle,
            style: titleStyle,
          ),
          const SizedBox(height: AppDimens.spacingSmall),
          ...dashboard.recentReceivedOccurrences.map(
            (occurrence) => TransactionOccurrenceCard(
              occurrence: occurrence,
              onTap: occurrence.receivedTransaction == null
                  ? null
                  : () => showOccurrenceTransactionDetails(
                      context,
                      data: data,
                      transaction: occurrence.receivedTransaction!,
                    ),
            ),
          ),
        ],
      ],
    );
  }
}

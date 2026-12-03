import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:bicount/core/themes/app_dimens.dart';
import 'package:bicount/core/themes/other_theme.dart';
import 'package:bicount/core/utils/date_format_utils.dart';
import 'package:bicount/core/utils/number_format_utils.dart';
import 'package:bicount/core/widgets/details_card.dart';
import 'package:bicount/features/planned_payments/domain/entities/transaction_dashboard_entity.dart';
import 'package:flutter/material.dart';

class TransactionOverviewMetrics extends StatelessWidget {
  const TransactionOverviewMetrics({
    super.key,
    required this.dashboard,
    required this.currencyCode,
    this.plansLabel,
  });

  final TransactionDashboardEntity dashboard;
  final String currencyCode;
  final String? plansLabel;

  @override
  Widget build(BuildContext context) {
    final incomeColor = Theme.of(context).extension<OtherTheme>()!.income!;
    final expenseColor = Theme.of(context).extension<OtherTheme>()!.expense!;
    final primaryColor = Theme.of(context).primaryColor;

    return Wrap(
      spacing: AppDimens.spacingMedium,
      runSpacing: AppDimens.spacingMedium,
      children: [
        _MetricCard(
          title: context.l10n.salaryOverdueTitle,
          value: NumberFormatUtils.compactCurrency(
            dashboard.overdueAmount,
            currencyCode: currencyCode,
          ),
          helper: '${dashboard.overdueCount} ${context.l10n.commonItems}',
          color: expenseColor,
        ),
        _MetricCard(
          title: context.l10n.salaryNextPaydayTitle,
          value: dashboard.nextExpectedDate == null
              ? '-'
              : formatDateWithoutYear(dashboard.nextExpectedDate!),
          helper:
              '${dashboard.plans.length} ${plansLabel ?? context.l10n.salaryPlansTitle}',
          color: primaryColor,
        ),
        dashboard.dueTodayAmount != 0.0
            ? _MetricCard(
                title: context.l10n.salaryDueTodayTitle,
                value: NumberFormatUtils.formatCurrency(
                  dashboard.dueTodayAmount,
                  currencyCode: currencyCode,
                ),
                helper:
                    '${dashboard.dueTodayCount} ${context.l10n.commonItems}',
                color: incomeColor,
                isFullWidth: true,
              )
            : const SizedBox.shrink(),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.helper,
    required this.color,
    this.isFullWidth = false,
  });

  final String title;
  final String value;
  final String helper;
  final Color color;
  final bool isFullWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isFullWidth
          ? MediaQuery.sizeOf(context).width - 32
          : (MediaQuery.sizeOf(context).width - 48) / 2,
      child: DetailsCard(
        isMargin: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: AppDimens.spacingSmall),
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: AppDimens.spacingExtraSmall),
            Text(helper, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

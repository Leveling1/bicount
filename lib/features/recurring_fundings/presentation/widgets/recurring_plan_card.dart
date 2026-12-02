import 'package:bicount/core/animations/bicount_pressable.dart';
import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:bicount/core/themes/app_colors.dart';
import 'package:bicount/core/themes/app_dimens.dart';
import 'package:bicount/core/utils/date_format_utils.dart';
import 'package:bicount/core/utils/formated_text.dart';
import 'package:bicount/core/utils/number_format_utils.dart';
import 'package:bicount/features/recurring_fundings/domain/entities/recurring_plan_scope.dart';
import 'package:bicount/features/recurring_fundings/domain/entities/recurring_plan_summary_entity.dart';
import 'package:flutter/material.dart';

class RecurringPlanCard extends StatelessWidget {
  const RecurringPlanCard({
    super.key,
    required this.scope,
    required this.summary,
    required this.referenceCurrencyCode,
    required this.onTap,
  });

  final RecurringPlanScope scope;
  final RecurringPlanSummaryEntity summary;
  final String referenceCurrencyCode;
  final VoidCallback onTap;

  bool get _isCharge => scope == RecurringPlanScope.charge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final sign = _isCharge ? '-' : '+';
    final color = _isCharge
        ? AppColors.negativeColorDark
        : AppColors.primaryColorDark;
    final icon = summary.isPaused
        ? Icons.pause
        : _isCharge
        ? Icons.arrow_upward
        : Icons.arrow_downward;
    final nextDate = summary.nextExpectedDate;
    final subtitle = [
      context.frequencyLabel(summary.recurringTransfert.frequency),
      if (nextDate != null) formatDateWithoutYear(nextDate),
    ].join(' · ');
    final status = summary.isPaused
        ? l10n.recurringPlanPaused
        : summary.isActive
        ? l10n.statusActive
        : l10n.statusInactive;
    final amount = NumberFormatUtils.formatCurrency(
      summary.recurringTransfert.amount,
      currencyCode: summary.recurringTransfert.currency,
    );

    return BicountPressable(
      hoverColor: theme.colorScheme.surfaceContainer,
      customBorder: RoundedSuperellipseBorder(
        borderRadius: BorderRadius.circular(AppDimens.borderRadiusLarge),
      ),
      onTap: onTap,
      child: Padding(
        padding: AppDimens.paddingSmallCard,
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: theme.cardColor,
              radius: AppDimens.transactionAvatarRadius,
              child: SizedBox(
                width: AppSizes.dp30,
                height: AppSizes.dp30,
                child: Icon(icon, color: theme.textTheme.bodyLarge?.color),
              ),
            ),
            AppDimens.spacerWidthMediumSmall,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    FormatedText().capitalizeFirstLetter(
                      summary.recurringTransfert.title,
                    ),
                    maxLines: AppDimens.maxLinesShort,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey.shade500,
                      fontSize: AppSizes.dp13,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$sign $amount',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: AppSizes.dp16,
                  ),
                ),
                Text(status, style: theme.textTheme.bodyMedium),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

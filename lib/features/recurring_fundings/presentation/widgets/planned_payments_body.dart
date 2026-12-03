import 'package:bicount/core/constants/transaction_types.dart';
import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:bicount/core/services/smooth_switcher.dart';
import 'package:bicount/core/themes/app_dimens.dart';
import 'package:bicount/features/currency/domain/entities/currency_config_entity.dart';
import 'package:bicount/features/main/presentation/bloc/main_bloc.dart';
import 'package:bicount/features/recurring_fundings/presentation/widgets/planned_payments_content.dart';
import 'package:bicount/features/planned_payments/domain/entities/transaction_dashboard_entity.dart';
import 'package:bicount/features/planned_payments/domain/services/transaction_dashboard_builder.dart';
import 'package:bicount/features/transaction/presentation/widgets/segment_control.dart';
import 'package:flutter/material.dart';

/// Planned payments page body. The salaries / expenses segment control is only
/// shown when the user has plans of both kinds; otherwise the single kind is
/// displayed directly.
class PlannedPaymentsBody extends StatelessWidget {
  const PlannedPaymentsBody({
    super.key,
    required this.state,
    required this.currencyConfig,
    required this.kind,
    required this.onDashboardsBuilt,
  });

  static const TransactionDashboardBuilder _builder =
      TransactionDashboardBuilder();
  static const Set<int> _salaryTypes = {TransactionTypes.salaryCode};
  static const Set<int> _expenseTypes = {
    TransactionTypes.otherRecurringExpenseCode,
  };

  final MainLoaded state;
  final CurrencyConfigEntity currencyConfig;
  final SegmentedControlController kind;
  final void Function(
    TransactionDashboardEntity salary,
    TransactionDashboardEntity expense,
  )
  onDashboardsBuilt;

  TransactionDashboardEntity _build(Set<int> planTypeIds) {
    return _builder.build(
      recurringTransferts: state.startData.recurringTransferts,
      transactions: state.startData.transactions,
      currencyConfig: currencyConfig,
      planTypeIds: planTypeIds,
    );
  }

  @override
  Widget build(BuildContext context) {
    final salary = _build(_salaryTypes);
    final expense = _build(_expenseTypes);
    onDashboardsBuilt(salary, expense);

    if (!salary.hasPlans && !expense.hasPlans) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.paddingLarge),
          child: Text(
            context.l10n.salaryEmptyState,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    final hasBoth = salary.hasPlans && expense.hasPlans;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimens.paddingMedium),
      child: Column(
        children: [
          if (hasBoth) ...[
            SegmentedControlWidget(
              controller: kind,
              labels: [
                context.l10n.plannedPaymentsSegmentSalaries,
                context.l10n.plannedPaymentsSegmentExpenses,
              ],
            ),
            AppDimens.spacerMedium,
          ],
          ListenableBuilder(
            listenable: kind,
            builder: (context, _) {
              final showExpense =
                  expense.hasPlans &&
                  (!salary.hasPlans || kind.selectedIndex == 1);
              return SmoothSwitcher(
                child: PlannedPaymentsContent(
                  key: ValueKey(showExpense),
                  dashboard: showExpense ? expense : salary,
                  currencyCode: state.startData.referenceCurrencyCode,
                  isExpense: showExpense,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

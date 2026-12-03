import 'package:bicount/core/constants/state_app.dart';
import 'package:bicount/core/constants/subscription_const.dart';
import 'package:bicount/core/constants/transaction_types.dart';
import 'package:bicount/features/currency/domain/entities/currency_config_entity.dart';
import 'package:bicount/features/recurring_fundings/data/models/recurring_transfert.model.dart';
import 'package:bicount/features/planned_payments/domain/services/transaction_dashboard_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const builder = TransactionDashboardBuilder();
  final config = CurrencyConfigEntity.fallback().copyWith(
    referenceCurrencyCode: 'USD',
  );
  final now = DateTime(2026, 12, 3);

  RecurringTransfertModel plan(int type, int executionMode, String title) =>
      RecurringTransfertModel(
        recurringTransfertId: title,
        uid: 'owner',
        recurringTransfertTypeId: type,
        title: title,
        amount: 100,
        currency: 'USD',
        senderId: 'owner',
        beneficiaryId: 'contact',
        frequency: Frequency.monthly,
        startDate: '2026-12-03',
        nextDueDate: '2026-12-03',
        executionMode: executionMode,
      );

  final plans = [
    plan(
      TransactionTypes.salaryCode,
      AppExecutionMode.manualConfirmation,
      'Salary',
    ),
    plan(
      TransactionTypes.otherRecurringExpenseCode,
      AppExecutionMode.manualConfirmation,
      'Rent',
    ),
    plan(
      TransactionTypes.subscriptionCode,
      AppExecutionMode.backendAutomatic,
      'Streaming',
    ),
  ];

  test('salaries stay the default and exclude expenses and subscriptions', () {
    final dashboard = builder.build(
      recurringTransferts: plans,
      transactions: const [],
      currencyConfig: config,
      now: now,
    );

    expect(dashboard.plans.map((item) => item.recurringTransfert.title), [
      'Salary',
    ]);
  });

  test('planned expenses expose their own plans and pending confirmation', () {
    final dashboard = builder.build(
      recurringTransferts: plans,
      transactions: const [],
      currencyConfig: config,
      planTypeIds: const {TransactionTypes.otherRecurringExpenseCode},
      now: now,
    );

    expect(dashboard.plans.map((item) => item.recurringTransfert.title), [
      'Rent',
    ]);
    expect(dashboard.attentionOccurrences.single.isExpense, isTrue);
    expect(dashboard.attentionOccurrences.single.requiresConfirmation, isTrue);
  });

  test('an automatic planned expense never asks for confirmation', () {
    final dashboard = builder.build(
      recurringTransferts: [
        plan(
          TransactionTypes.otherRecurringExpenseCode,
          AppExecutionMode.backendAutomatic,
          'Gym',
        ),
      ],
      transactions: const [],
      currencyConfig: config,
      planTypeIds: const {TransactionTypes.otherRecurringExpenseCode},
      now: now,
    );

    expect(dashboard.hasPlans, isTrue);
    expect(dashboard.hasAttention, isFalse);
  });
}

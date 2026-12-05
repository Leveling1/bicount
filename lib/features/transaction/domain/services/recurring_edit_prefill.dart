import 'package:bicount/core/constants/state_app.dart';
import 'package:bicount/core/constants/subscription_const.dart';
import 'package:bicount/core/constants/transaction_types.dart';
import 'package:bicount/features/recurring_fundings/data/models/recurring_transfert.model.dart';
import 'package:bicount/features/transaction/domain/entities/transaction_entity.dart';

/// Recurring options shown, read-only, when editing one occurrence of a
/// recurring plan. Editing the occurrence never changes the plan itself.
class RecurringEditPrefill {
  const RecurringEditPrefill({
    required this.frequency,
    required this.typeId,
    required this.executionMode,
    required this.reminderEnabled,
  });

  final int frequency;
  final int typeId;
  final int executionMode;
  final bool reminderEnabled;

  static const _frequencies = [
    Frequency.weekly,
    Frequency.monthly,
    Frequency.quarterly,
    Frequency.yearly,
  ];

  /// Null when [transaction] is not an occurrence of a recurring plan.
  ///
  /// [plan] is the plan the occurrence belongs to, when it is still known
  /// locally. Without it the options are rebuilt from the row itself.
  static RecurringEditPrefill? resolve(
    TransactionEntity transaction, {
    RecurringTransfertModel? plan,
  }) {
    final originId = transaction.originId;
    if (originId == null || originId.isEmpty) {
      return null;
    }

    if (plan != null && plan.recurringTransfertId == originId) {
      return RecurringEditPrefill(
        frequency: plan.frequency,
        typeId: plan.recurringTransfertTypeId,
        executionMode: AppExecutionMode.normalize(plan.executionMode),
        reminderEnabled: plan.reminderEnabled,
      );
    }

    final type = transaction.type;
    final isRecurringType =
        TransactionTypes.expenseTypes.contains(type) ||
        TransactionTypes.incomeTypes.contains(type);
    if (!isRecurringType) {
      return null;
    }

    final frequency = transaction.frequency;
    return RecurringEditPrefill(
      frequency: _frequencies.contains(frequency)
          ? frequency!
          : Frequency.monthly,
      typeId: type,
      executionMode: type == TransactionTypes.subscriptionCode
          ? AppExecutionMode.backendAutomatic
          : AppExecutionMode.manualConfirmation,
      reminderEnabled: true,
    );
  }
}

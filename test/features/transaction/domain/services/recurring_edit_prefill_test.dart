import 'package:bicount/core/constants/state_app.dart';
import 'package:bicount/core/constants/subscription_const.dart';
import 'package:bicount/core/constants/transaction_types.dart';
import 'package:bicount/features/recurring_fundings/data/models/recurring_transfert.model.dart';
import 'package:bicount/features/transaction/domain/entities/transaction_entity.dart';
import 'package:bicount/features/transaction/domain/services/recurring_edit_prefill.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionEntity _transaction({
  required int type,
  String? originId,
  int? frequency,
}) {
  return TransactionEntity(
    tid: 'tx-1',
    gtid: 'group-1',
    name: 'Row',
    type: type,
    date: DateTime(2026, 11, 1),
    amount: 10,
    currency: 'USD',
    frequency: frequency,
    originId: originId,
    sender: 'user-1',
    beneficiary: 'friend-1',
    note: '',
  );
}

RecurringTransfertModel _plan() {
  return RecurringTransfertModel(
    recurringTransfertId: 'plan-1',
    uid: 'user-1',
    recurringTransfertTypeId: TransactionTypes.salaryCode,
    title: 'Salary',
    amount: 1000,
    currency: 'USD',
    senderId: 'friend-1',
    beneficiaryId: 'user-1',
    frequency: Frequency.quarterly,
    startDate: '2026-01-01',
    nextDueDate: '2026-12-01',
    executionMode: AppExecutionMode.backendAutomatic,
    reminderEnabled: false,
  );
}

void main() {
  test('a plain transaction has no recurring prefill', () {
    final prefill = RecurringEditPrefill.resolve(
      _transaction(type: TransactionTypes.expenseCode),
    );

    expect(prefill, isNull);
  });

  test('a debt row linked by origin_id has no recurring prefill', () {
    final prefill = RecurringEditPrefill.resolve(
      _transaction(type: TransactionTypes.debtCode, originId: 'debt-1'),
    );

    expect(prefill, isNull);
  });

  test('an occurrence copies the options of its plan', () {
    final prefill = RecurringEditPrefill.resolve(
      _transaction(type: TransactionTypes.salaryCode, originId: 'plan-1'),
      plan: _plan(),
    );

    expect(prefill?.typeId, TransactionTypes.salaryCode);
    expect(prefill?.frequency, Frequency.quarterly);
    expect(prefill?.executionMode, AppExecutionMode.backendAutomatic);
    expect(prefill?.reminderEnabled, isFalse);
  });

  test('an occurrence whose plan is unknown is rebuilt from the row', () {
    final prefill = RecurringEditPrefill.resolve(
      _transaction(
        type: TransactionTypes.subscriptionCode,
        originId: 'plan-gone',
        frequency: Frequency.yearly,
      ),
    );

    expect(prefill?.typeId, TransactionTypes.subscriptionCode);
    expect(prefill?.frequency, Frequency.yearly);
    expect(prefill?.executionMode, AppExecutionMode.backendAutomatic);
    expect(prefill?.reminderEnabled, isTrue);
  });
}

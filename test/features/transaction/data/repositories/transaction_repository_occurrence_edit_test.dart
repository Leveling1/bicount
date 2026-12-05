import 'package:bicount/core/constants/friend_const.dart';
import 'package:bicount/core/constants/subscription_const.dart';
import 'package:bicount/core/constants/transaction_types.dart';
import 'package:bicount/features/recurring_fundings/data/models/recurring_transfert.model.dart';
import 'package:bicount/features/transaction/data/repositories/transaction_repository_impl.dart';
import 'package:bicount/features/transaction/domain/entities/create_transaction_request_entity.dart';
import 'package:bicount/features/transaction/domain/entities/transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';

import 'transaction_repository_impl_test_support.dart';

TransactionEntity _subscriptionOccurrence() {
  return TransactionEntity(
    uid: 'user-1',
    tid: 'occurrence-1',
    gtid: 'group-occurrence-1',
    name: 'Netflix',
    type: TransactionTypes.subscriptionCode,
    date: DateTime(2026, 11, 3),
    amount: 15,
    currency: 'USD',
    frequency: Frequency.monthly,
    originId: 'plan-1',
    originOccurrenceDate: DateTime(2026, 11, 1).toIso8601String(),
    sender: 'user-1',
    beneficiary: 'friend-1',
    note: '',
  );
}

/// What the expense form sends for an occurrence: plain expense type, no
/// recurring options, since the plan section is read-only.
CreateTransactionRequestEntity _occurrenceEditRequest() {
  return CreateTransactionRequestEntity(
    name: 'Netflix Premium',
    date: DateTime(2026, 11, 4).toIso8601String(),
    totalAmount: 18,
    currency: 'USD',
    sender: currentUser(),
    note: 'Price raised',
    transactionType: TransactionTypes.expenseCode,
    splitMode: TransactionSplitMode.equal,
    splits: [
      TransactionSplitInputEntity(
        beneficiary: draftParty(
          username: 'Netflix',
          relationType: FriendConst.friend,
        ),
      ),
    ],
  );
}

void main() {
  test(
    'editing a plan occurrence rewrites that row only and keeps its type and plan link',
    () async {
      final localDataSource = FakeTransactionLocalDataSource();
      RecurringTransfertModel? savedPlan;
      final repository = TransactionRepositoryImpl(
        localDataSource,
        saveRecurringTransfert: (plan) async => savedPlan = plan,
      );
      final occurrence = _subscriptionOccurrence();
      final request = _occurrenceEditRequest();

      await repository.updateTransaction(occurrence, request);

      final updated = localDataSource.updatedTransaction;
      expect(savedPlan, isNull);
      expect(updated, isNotNull);
      expect(updated?.previousTransaction.tid, occurrence.tid);
      expect(updated?.type, TransactionTypes.subscriptionCode);
      expect(updated?.originId, 'plan-1');
      expect(updated?.originOccurrenceDate, occurrence.originOccurrenceDate);
      expect(updated?.frequency, Frequency.monthly);
      expect(updated?.title, 'Netflix Premium');
      expect(updated?.amount, 18);
      expect(updated?.date, request.date);
    },
  );
}

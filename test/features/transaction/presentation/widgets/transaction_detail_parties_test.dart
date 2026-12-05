import 'package:bicount/core/constants/transaction_types.dart';
import 'package:bicount/features/transaction/domain/entities/transaction_entity.dart';
import 'package:bicount/features/transaction/presentation/widgets/transaction_detail_content.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionEntity _transaction(int type) => TransactionEntity(
  tid: 't',
  gtid: 'g',
  name: 'n',
  type: type,
  date: DateTime(2026, 12, 1),
  amount: 1,
  currency: 'USD',
  sender: 'u',
  beneficiary: 'u',
  note: '',
);

void main() {
  test('the sender and beneficiary card is left out of internal transfers', () {
    expect(
      transactionShowsParties(
        _transaction(TransactionTypes.walletTransferCode),
      ),
      isFalse,
    );
    for (final type in [
      TransactionTypes.expenseCode,
      TransactionTypes.incomeCode,
      TransactionTypes.debtCode,
    ]) {
      expect(transactionShowsParties(_transaction(type)), isTrue);
    }
  });
}

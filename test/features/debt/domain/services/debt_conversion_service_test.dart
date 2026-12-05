import 'package:bicount/core/constants/transaction_types.dart';
import 'package:bicount/features/debt/domain/services/debt_conversion_service.dart';
import 'package:bicount/features/transaction/data/models/transaction.model.dart';
import 'package:flutter_test/flutter_test.dart';

const _me = 'me-uid';
const _other = 'friend-sid';

TransactionModel _tx({required String sender, required String beneficiary}) =>
    TransactionModel(
      tid: 'tx-1',
      uid: _me,
      gtid: 'g-1',
      name: 'Loan',
      type: TransactionTypes.debtCode,
      beneficiaryId: beneficiary,
      beneficiaryWalletId: 'wallet-b',
      senderId: sender,
      senderWalletId: 'wallet-a',
      date: '2026-12-01T10:00:00.000',
      note: 'note',
      amount: 120,
      currency: 'EUR',
      referenceCurrencyCode: 'USD',
      convertedAmount: 130,
      amountCdf: 350000,
      rateToCdf: 2900,
      fxRateDate: '2026-12-01',
      fxSnapshotId: 'snap-1',
      category: 2,
      image: 'img',
      createdAt: '2026-12-01T09:00:00.000',
      originId: 'debt-1',
      generationMode: 0,
    );

void main() {
  const service = DebtConversionService();
  final myIds = {_me};

  int typeOf(TransactionModel tx, {bool lender = true, bool repay = false}) =>
      service.ordinaryType(
        transaction: tx,
        myIds: myIds,
        iAmLender: lender,
        isRepayment: repay,
      );

  group('ordinaryType', () {
    test('money I sent becomes an expense', () {
      expect(
        typeOf(_tx(sender: _me, beneficiary: _other)),
        TransactionTypes.expenseCode,
      );
    });

    test('money I received becomes an income', () {
      expect(
        typeOf(_tx(sender: _other, beneficiary: _me), lender: false),
        TransactionTypes.incomeCode,
      );
    });

    test('a repayment follows its own direction, not the principal', () {
      // The lender (me) receives the repayment: an income.
      expect(
        typeOf(_tx(sender: _other, beneficiary: _me), repay: true),
        TransactionTypes.incomeCode,
      );
      // The borrower (me) sends the repayment: an expense.
      expect(
        typeOf(
          _tx(sender: _me, beneficiary: _other),
          lender: false,
          repay: true,
        ),
        TransactionTypes.expenseCode,
      );
    });

    test('falls back on the debt role when no side is recognized', () {
      final unknown = _tx(sender: 'a', beneficiary: 'b');
      expect(typeOf(unknown), TransactionTypes.expenseCode);
      expect(typeOf(unknown, repay: true), TransactionTypes.incomeCode);
      expect(typeOf(unknown, lender: false), TransactionTypes.incomeCode);
      expect(
        typeOf(unknown, lender: false, repay: true),
        TransactionTypes.expenseCode,
      );
    });
  });

  test('asOrdinary drops the debt link and keeps everything else', () {
    final source = _tx(sender: _me, beneficiary: _other);
    final result = service.asOrdinary(source, TransactionTypes.expenseCode);

    expect(result.type, TransactionTypes.expenseCode);
    expect(result.originId, isNull);
    expect(result.tid, source.tid);
    expect(result.gtid, source.gtid);
    expect(result.uid, source.uid);
    expect(result.amount, source.amount);
    expect(result.currency, source.currency);
    expect(result.date, source.date);
    expect(result.createdAt, source.createdAt);
    expect(result.senderWalletId, 'wallet-a');
    expect(result.beneficiaryWalletId, 'wallet-b');
    expect(result.convertedAmount, 130);
    expect(result.amountCdf, 350000);
    expect(result.rateToCdf, 2900);
    expect(result.fxSnapshotId, 'snap-1');
    expect(result.referenceCurrencyCode, 'USD');
  });
}

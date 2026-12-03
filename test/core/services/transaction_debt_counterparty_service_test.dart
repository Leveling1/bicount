import 'package:bicount/core/constants/transaction_types.dart';
import 'package:bicount/core/services/transaction_debt_counterparty_service.dart';
import 'package:bicount/features/debt/data/models/debt.model.dart';
import 'package:bicount/features/main/data/models/friends.model.dart';
import 'package:bicount/features/transaction/domain/entities/transaction_entity.dart';
import 'package:flutter_test/flutter_test.dart';

const _me = 'me-uid';

FriendsModel _friend(String sid, String name, {String? uid}) => FriendsModel(
  sid: sid,
  uid: uid,
  image: '',
  username: name,
  email: '',
  relationType: 0,
);

DebtModel _debt({required String lender, required String borrower}) =>
    DebtModel(
      debtId: 'debt-1',
      createdBy: _me,
      lenderId: lender,
      borrowerId: borrower,
      principalTransactionId: 'tx-1',
      title: 'Loan',
      currency: 'USD',
      principalAmount: 100,
      expectedRepaymentAmount: 100,
      remainingAmount: 100,
      dueDate: '2026-12-31T00:00:00.000',
    );

TransactionEntity _tx({
  int type = TransactionTypes.debtCode,
  String? originId = 'debt-1',
  String sender = _me,
  String beneficiary = 'friend-sid',
}) => TransactionEntity(
  tid: 'tx-1',
  gtid: 'g-1',
  uid: _me,
  name: 'Loan',
  type: type,
  date: DateTime(2026, 12, 3, 10, 30),
  amount: 100,
  currency: 'USD',
  originId: originId,
  sender: sender,
  beneficiary: beneficiary,
  note: '',
);

void main() {
  const service = TransactionDebtCounterpartyService();
  final friends = [_friend('friend-sid', 'Jean')];

  DebtCounterparty? resolve(
    TransactionEntity tx,
    DebtModel debt, [
    List<FriendsModel>? list,
  ]) => service.resolve(
    transaction: tx,
    currentUserId: _me,
    friends: list ?? friends,
    debts: [debt],
  );

  test('lender sees the borrower as the one who owes', () {
    final result = resolve(_tx(), _debt(lender: _me, borrower: 'friend-sid'));
    expect(result?.role, DebtCounterpartyRole.borrower);
    expect(result?.name, 'Jean');
  });

  test('borrower sees the lender as the one to repay', () {
    final result = resolve(
      _tx(sender: 'friend-sid', beneficiary: _me),
      _debt(lender: 'friend-sid', borrower: _me),
    );
    expect(result?.role, DebtCounterpartyRole.lender);
    expect(result?.name, 'Jean');
  });

  test('a repayment keeps the role of the debt, not the money direction', () {
    // The borrower sends the money back: sender is the borrower (me).
    final result = resolve(
      _tx(sender: _me, beneficiary: 'friend-sid'),
      _debt(lender: 'friend-sid', borrower: _me),
    );
    expect(result?.role, DebtCounterpartyRole.lender);
    expect(result?.name, 'Jean');
  });

  test('a linked self profile counts as me', () {
    final list = [_friend('my-profile', 'Me', uid: _me), ..._friend2()];
    final result = resolve(
      _tx(),
      _debt(lender: 'my-profile', borrower: 'friend-sid'),
      list,
    );
    expect(result?.role, DebtCounterpartyRole.borrower);
  });

  test('counterparty is found through the linked account id', () {
    final list = [_friend('local-sid', 'Jean', uid: 'jean-uid')];
    final result = resolve(
      _tx(),
      _debt(lender: _me, borrower: 'jean-uid'),
      list,
    );
    expect(result?.name, 'Jean');
  });

  test('returns null so the card keeps the time', () {
    final debt = _debt(lender: _me, borrower: 'friend-sid');
    expect(resolve(_tx(type: TransactionTypes.expenseCode), debt), isNull);
    expect(resolve(_tx(originId: null), debt), isNull);
    expect(resolve(_tx(originId: 'other'), debt), isNull);
    expect(resolve(_tx(), debt, const []), isNull);
    expect(resolve(_tx(), debt, [_friend('friend-sid', '  ')]), isNull);
    expect(
      resolve(_tx(), _debt(lender: 'x', borrower: 'friend-sid')),
      isNull,
    );
  });
}

List<FriendsModel> _friend2() => [_friend('friend-sid', 'Jean')];

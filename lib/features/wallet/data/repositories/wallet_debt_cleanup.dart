import 'package:bicount/core/offline/offline_codecs.g.dart';
import 'package:bicount/features/transaction/data/models/transaction.model.dart';
import 'package:sqflite_common/sqlite_api.dart';

typedef DeleteDebtLinkedTransaction =
    Future<void> Function(TransactionModel transaction);

/// Removes the debt-linked operations of a wallet through the debt flow, so
/// debt totals stay correct. Principals go first: removing one also removes
/// its repayments, which are then skipped.
Future<void> deleteWalletDebtOperations({
  required Database db,
  required String uid,
  required String walletId,
  required DeleteDebtLinkedTransaction deleteDebtLinked,
}) async {
  final table = transactionModelCodec.localTable;
  final debts = debtModelCodec.localTable;
  final rows = await db.rawQuery(
    'SELECT t.*, (t.tid IN (SELECT principal_transaction_id FROM $debts)) '
    'AS is_principal FROM $table t '
    'WHERE t.uid = ? AND (t.sender_wallet_id = ? OR t.beneficiary_wallet_id = ?) '
    'AND (t.tid IN (SELECT principal_transaction_id FROM $debts) '
    'OR t.origin_id IN (SELECT debt_id FROM $debts)) '
    'ORDER BY is_principal DESC',
    [uid, walletId, walletId],
  );
  for (final row in rows) {
    final tid = row['tid'] as String;
    final stillThere = await db.query(
      table,
      columns: ['tid'],
      where: 'tid = ?',
      whereArgs: [tid],
      limit: 1,
    );
    if (stillThere.isEmpty) continue;
    await deleteDebtLinked(transactionModelCodec.fromLocal(row));
  }
}

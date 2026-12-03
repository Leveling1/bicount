import 'package:bicount/features/wallet/data/repositories/wallet_debt_cleanup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;

  setUp(() async {
    sqfliteFfiInit();
    db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await db.execute('''
      CREATE TABLE TransactionModel (
        tid TEXT PRIMARY KEY, uid TEXT, gtid TEXT, name TEXT, type INTEGER,
        sender_id TEXT, beneficiary_id TEXT, date TEXT, note TEXT, amount REAL,
        currency TEXT, origin_id TEXT,
        sender_wallet_id TEXT, beneficiary_wallet_id TEXT
      )
    ''');
    await db.execute(
      'CREATE TABLE DebtModel (debt_id TEXT PRIMARY KEY, '
      'principal_transaction_id TEXT)',
    );
    Future<void> tx(String id, {String? origin, String? sender, String? to}) =>
        db.insert('TransactionModel', {
          'tid': id,
          'uid': 'me',
          'gtid': id,
          'name': id,
          'type': 0,
          'sender_id': 'me',
          'beneficiary_id': 'friend',
          'date': '2026-12-01T00:00:00',
          'note': '',
          'amount': 1.0,
          'currency': 'USD',
          'origin_id': origin,
          'sender_wallet_id': sender,
          'beneficiary_wallet_id': to,
        });
    await db.insert('DebtModel', {
      'debt_id': 'debt',
      'principal_transaction_id': 'principal',
    });
    await tx('plain', sender: 'cash');
    await tx('repayment', origin: 'debt', to: 'cash');
    await tx('principal', sender: 'cash');
    await tx('elsewhere', origin: 'debt', to: 'bank');
  });
  tearDown(() => db.close());

  test('debt operations go through the debt flow, principal first', () async {
    final handled = <String>[];
    await deleteWalletDebtOperations(
      db: db,
      uid: 'me',
      walletId: 'cash',
      deleteDebtLinked: (transaction) async {
        handled.add(transaction.tid!);
        // Removing the principal removes every repayment as well.
        if (transaction.tid == 'principal') {
          await db.delete('TransactionModel', where: "origin_id = 'debt'");
          await db.delete('TransactionModel', where: "tid = 'principal'");
        }
      },
    );
    expect(handled, ['principal']);
  });

  test('plain operations are left to the wallet deletion', () async {
    final handled = <String>[];
    await deleteWalletDebtOperations(
      db: db,
      uid: 'me',
      walletId: 'cash',
      deleteDebtLinked: (transaction) async => handled.add(transaction.tid!),
    );
    expect(handled, ['principal', 'repayment']);
    expect(handled, isNot(contains('plain')));
  });

  test('another account is never touched', () async {
    final handled = <String>[];
    await deleteWalletDebtOperations(
      db: db,
      uid: 'someone-else',
      walletId: 'cash',
      deleteDebtLinked: (transaction) async => handled.add(transaction.tid!),
    );
    expect(handled, isEmpty);
  });
}

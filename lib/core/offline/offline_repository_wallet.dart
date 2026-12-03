part of 'repository.dart';

extension OfflineRepositoryWallet on Repository {
  Future<void> assignTransactionWallet({
    required String tid,
    required bool isSender,
    required String walletId,
  }) async {
    if (!BackendEnvironment.walletsEnabled) {
      throw StateError('Wallets are disabled for this build.');
    }
    final (uid, db) = await _writableDatabase();
    final codec = transactionModelCodec;
    final field = isSender ? 'sender_wallet_id' : 'beneficiary_wallet_id';
    final localRows = await db.query(
      codec.localTable,
      where: 'tid = ?',
      whereArgs: [tid],
    );
    final model = codec.fromLocal(localRows.single);
    final wallet = await db.query(
      walletModelCodec.localTable,
      where: 'wallet_id = ? AND owner_uid = ? AND archived_at IS NULL',
      whereArgs: [walletId, uid],
    );
    if (wallet.isEmpty && walletId != WalletModel.principalId(uid)) {
      throw StateError('Wallet is unavailable.');
    }
    final party = isSender ? model.senderId : model.beneficiaryId;
    if (party != uid) {
      final aliases = await db.query(
        'FriendsModel',
        where: 'sid = ? AND uid = ?',
        whereArgs: [party, uid],
        limit: 1,
      );
      if (aliases.isEmpty) throw StateError('Transaction side is unavailable.');
    }
    if (model.uid == uid) {
      final edited = codec.fromLocal({...localRows.single, field: walletId});
      await upsert(edited);
      return;
    }
    await OfflineOutbox(db).commit(
      OfflineOperation(
        userId: uid,
        collection: codec.table,
        recordId: tid,
        action: 'transaction_wallet',
        payload: {
          'p_tid': tid,
          'p_is_sender': isSender,
          'p_wallet_id': walletId,
        },
      ),
      (tx) => tx.update(
        codec.localTable,
        {field: walletId},
        where: 'tid = ?',
        whereArgs: [tid],
      ),
    );
    notifyType(codec.modelType);
    _sync.schedule();
  }

  /// Removes a wallet and the operations its owner created on it, in one local
  /// transaction. Operations created by another account keep existing: only
  /// their pointer is cleared, so they fall back to the Principal wallet.
  Future<void> deleteWallet(String walletId) async {
    if (!BackendEnvironment.walletsEnabled) {
      throw StateError('Wallets are disabled for this build.');
    }
    final (uid, db) = await _writableDatabase();
    final wallets = await db.query(
      walletModelCodec.localTable,
      where: 'wallet_id = ? AND owner_uid = ? AND is_default = 0',
      whereArgs: [walletId, uid],
    );
    if (wallets.isEmpty || walletId == WalletModel.principalId(uid)) {
      throw StateError('Wallet is unavailable.');
    }
    final codec = transactionModelCodec;
    final linked = await db.query(
      codec.localTable,
      where: 'sender_wallet_id = ? OR beneficiary_wallet_id = ?',
      whereArgs: [walletId, walletId],
    );
    final editTime = BackendEnvironment.usesGuardedSync
        ? OfflineConflictClock.instance.estimate()
        : null;
    final operations = <OfflineOperation>[];
    for (final row in linked) {
      final tid = row['tid'] as String;
      final owned = codec.fromLocal(row).uid == uid;
      operations.add(
        OfflineOperation(
          userId: uid,
          collection: codec.table,
          recordId: tid,
          action: owned ? 'delete' : 'transaction_wallet',
          payload: owned
              ? {codec.key: tid}
              : {
                  'p_tid': tid,
                  'p_is_sender': row['sender_wallet_id'] == walletId,
                  'p_wallet_id': null,
                },
          editedEarliest: owned ? editTime?.earliest : null,
          editedLatest: owned ? editTime?.latest : null,
        ),
      );
    }
    operations.add(
      OfflineOperation(
        userId: uid,
        collection: walletModelCodec.table,
        recordId: walletId,
        action: 'wallet_delete',
        payload: {'p_wallet_id': walletId},
      ),
    );
    await OfflineOutbox(db).commitBatch(operations, (tx, operation) async {
      if (operation.action == 'delete') {
        await tx.delete(
          codec.localTable,
          where: 'tid = ?',
          whereArgs: [operation.recordId],
        );
      } else if (operation.action == 'transaction_wallet') {
        await tx.update(
          codec.localTable,
          {
            operation.payload['p_is_sender'] == true
                    ? 'sender_wallet_id'
                    : 'beneficiary_wallet_id':
                null,
          },
          where: 'tid = ?',
          whereArgs: [operation.recordId],
        );
      } else {
        for (final column in ['lender_wallet_id', 'borrower_wallet_id']) {
          await tx.update(
            debtModelCodec.localTable,
            {column: null},
            where: '$column = ?',
            whereArgs: [walletId],
          );
        }
        await tx.delete(
          walletModelCodec.localTable,
          where: 'wallet_id = ?',
          whereArgs: [walletId],
        );
      }
    });
    notifyType(codec.modelType);
    notifyType(walletModelCodec.modelType);
    notifyType(debtModelCodec.modelType);
    _sync.schedule();
  }
}

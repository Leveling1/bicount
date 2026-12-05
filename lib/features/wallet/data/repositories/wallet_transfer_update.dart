import 'package:bicount/core/constants/transaction_types.dart';
import 'package:bicount/core/offline/offline_codecs.g.dart';
import 'package:bicount/core/offline/repository.dart';
import 'package:bicount/features/transaction/data/models/transaction.model.dart';
import 'package:bicount/features/wallet/data/models/wallet_model.dart';

/// Rewrites an existing internal transfer of the current user in place. The
/// exchange metadata is kept only while the amount and currency are unchanged,
/// like a new transfer, which stores none.
Future<void> updateWalletTransfer(
  Repository repository, {
  required String tid,
  required WalletModel from,
  required WalletModel to,
  required double amount,
  required String currency,
  required String title,
  required DateTime date,
}) async {
  final uid = repository.currentUserId;
  if (uid == null ||
      from.ownerUid != uid ||
      to.ownerUid != uid ||
      from.id == to.id ||
      !amount.isFinite ||
      amount <= 0) {
    throw ArgumentError('Invalid wallet transfer.');
  }
  final codec = transactionModelCodec;
  final rows = await (await repository.database()).query(
    codec.localTable,
    where: 'tid = ?',
    whereArgs: [tid],
  );
  final stored = rows.isEmpty ? null : codec.fromLocal(rows.single);
  if (stored == null ||
      stored.uid != uid ||
      stored.type != TransactionTypes.walletTransferCode) {
    throw StateError('Transfer is unavailable.');
  }
  final principal = WalletModel.principalId(uid);
  final keptSource = stored.senderWalletId ?? principal;
  final keptTarget = stored.beneficiaryWalletId ?? principal;
  if ((from.archivedAt != null && from.id != keptSource) ||
      (to.archivedAt != null && to.id != keptTarget)) {
    throw ArgumentError('Invalid wallet transfer.');
  }
  final sameMoney = stored.amount == amount && stored.currency == currency;
  await repository.upsert(
    TransactionModel(
      tid: stored.tid,
      uid: uid,
      gtid: stored.gtid,
      name: title,
      type: TransactionTypes.walletTransferCode,
      beneficiaryId: stored.beneficiaryId,
      senderId: stored.senderId,
      senderWalletId: from.id,
      beneficiaryWalletId: to.id,
      date: date.toUtc().toIso8601String(),
      note: stored.note,
      amount: amount,
      currency: currency,
      referenceCurrencyCode: sameMoney ? stored.referenceCurrencyCode : null,
      convertedAmount: sameMoney ? stored.convertedAmount : null,
      amountCdf: sameMoney ? stored.amountCdf : null,
      rateToCdf: sameMoney ? stored.rateToCdf : null,
      fxRateDate: sameMoney ? stored.fxRateDate : null,
      fxSnapshotId: sameMoney ? stored.fxSnapshotId : null,
      image: stored.image,
      frequency: stored.frequency,
      category: stored.category,
      createdAt: stored.createdAt,
      generationMode: stored.generationMode,
    ),
  );
}

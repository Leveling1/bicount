import 'package:bicount/features/wallet/data/models/wallet_model.dart';

typedef WalletBalance = ({String walletId, String currency, int minor});

const walletAmountScale = 100;

abstract interface class WalletRepository {
  Stream<List<WalletModel>> watch();
  Future<List<WalletBalance>> balances();
  Future<void> assignTransaction({
    required String tid,
    required bool isSender,
    required String walletId,
  });
  Future<void> save({
    WalletModel? existing,
    required String name,
    required WalletKind kind,
    WalletCardNetwork? network,
    WalletMobileOperator? mobileOperator,
    required int color,
    bool archived = false,
  });

  /// Deletes the wallet and the operations its owner created on it. Operations
  /// created by another account only fall back to the Principal wallet.
  Future<void> delete(WalletModel wallet);
  Future<void> transfer({
    required WalletModel from,
    required WalletModel to,
    required double amount,
    required String currency,
    required String title,
    required DateTime date,
  });

  /// Rewrites an existing internal transfer of the current user in place.
  Future<void> updateTransfer({
    required String tid,
    required WalletModel from,
    required WalletModel to,
    required double amount,
    required String currency,
    required String title,
    required DateTime date,
  });
}

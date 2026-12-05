import 'package:bicount/core/utils/form_date_utils.dart';
import 'package:bicount/features/transaction/domain/entities/transaction_entity.dart';
import 'package:bicount/features/wallet/data/models/wallet_model.dart';
import 'package:bicount/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:flutter/material.dart';

/// A missing wallet pointer belongs to the Principal wallet.
String? initialTransferWalletId(List<WalletModel> wallets, String? pointer) {
  final id =
      pointer ?? wallets.where((wallet) => wallet.isDefault).firstOrNull?.id;
  return wallets.any((wallet) => wallet.id == id) ? id : null;
}

String formatTransferAmount(double amount) =>
    amount == amount.truncateToDouble()
    ? amount.toStringAsFixed(0)
    : amount.toString();

/// Keeps the original time of day while the edited day is unchanged.
DateTime resolveTransferDate(String raw, DateTime? initial) {
  final picked = parseFormDate(raw);
  if (initial != null &&
      picked != null &&
      DateUtils.isSameDay(initial, picked)) {
    return initial;
  }
  return DateTime.parse(resolveFormDateToIso(raw));
}

/// Creates the transfer, or rewrites [initial] when the form is editing it.
Future<void> submitWalletTransfer(
  WalletRepository repository, {
  TransactionEntity? initial,
  required WalletModel from,
  required WalletModel to,
  required double amount,
  required String currency,
  required String title,
  required DateTime date,
}) => initial == null
    ? repository.transfer(
        from: from,
        to: to,
        amount: amount,
        currency: currency,
        title: title,
        date: date,
      )
    : repository.updateTransfer(
        tid: initial.tid,
        from: from,
        to: to,
        amount: amount,
        currency: currency,
        title: title,
        date: date,
      );

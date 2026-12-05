import 'package:bicount/core/widgets/custom_bottom_sheet.dart';
import 'package:bicount/features/main/domain/entities/main_entity.dart';
import 'package:bicount/features/transaction/data/models/transaction.model.dart';
import 'package:bicount/features/transaction/domain/entities/transaction_detail_args.dart';
import 'package:bicount/features/transaction/domain/entities/transaction_entity.dart';
import 'package:bicount/features/transaction/presentation/screens/detail_transaction_screen.dart';
import 'package:flutter/material.dart';

/// Opens the counted transaction behind a received or paid occurrence in the
/// same detail sheet as the Transaction page.
void showOccurrenceTransactionDetails(
  BuildContext context, {
  required MainEntity data,
  required TransactionModel transaction,
}) {
  final entity = TransactionEntity.fromTransaction(transaction);
  showCustomBottomSheet(
    context: context,
    minHeight: 0.95,
    color: null,
    child: DetailTransactionScreen(
      key: ValueKey(entity.tid),
      transaction: TransactionDetailArgs(
        user: data.user,
        transactionDetail: entity,
        friends: data.friends,
        debts: data.debts,
      ),
    ),
  );
}

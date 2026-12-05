import 'package:bicount/core/constants/transaction_types.dart';
import 'package:bicount/features/transaction/data/models/transaction.model.dart';

/// Rules for turning a debt's transactions into ordinary ones.
class DebtConversionService {
  const DebtConversionService();

  /// Money the user sent is an expense, money the user received is an income.
  ///
  /// When neither side is recognized as the user, the debt role decides: the
  /// lender sends the principal and receives repayments, the borrower the
  /// opposite.
  int ordinaryType({
    required TransactionModel transaction,
    required Set<String> myIds,
    required bool iAmLender,
    required bool isRepayment,
  }) {
    if (myIds.contains(transaction.senderId)) {
      return TransactionTypes.expenseCode;
    }
    if (myIds.contains(transaction.beneficiaryId)) {
      return TransactionTypes.incomeCode;
    }
    return iAmLender != isRepayment
        ? TransactionTypes.expenseCode
        : TransactionTypes.incomeCode;
  }

  /// Same row, same amounts and FX, with the debt type and link removed.
  TransactionModel asOrdinary(TransactionModel transaction, int type) {
    return TransactionModel(
      tid: transaction.tid,
      uid: transaction.uid,
      gtid: transaction.gtid,
      name: transaction.name,
      type: type,
      beneficiaryId: transaction.beneficiaryId,
      beneficiaryWalletId: transaction.beneficiaryWalletId,
      senderId: transaction.senderId,
      senderWalletId: transaction.senderWalletId,
      date: transaction.date,
      note: transaction.note,
      amount: transaction.amount,
      currency: transaction.currency,
      referenceCurrencyCode: transaction.referenceCurrencyCode,
      convertedAmount: transaction.convertedAmount,
      amountCdf: transaction.amountCdf,
      rateToCdf: transaction.rateToCdf,
      fxRateDate: transaction.fxRateDate,
      fxSnapshotId: transaction.fxSnapshotId,
      category: transaction.category,
      image: transaction.image,
      frequency: transaction.frequency,
      createdAt: transaction.createdAt,
      originId: null,
      originOccurrenceDate: transaction.originOccurrenceDate,
      recurringTransfertId: transaction.recurringTransfertId,
      recurringOccurrenceDate: transaction.recurringOccurrenceDate,
      generationMode: transaction.generationMode,
    );
  }
}

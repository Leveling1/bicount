part of 'debt_repository_impl.dart';

extension on DebtRepositoryImpl {
  /// Turns a debt into ordinary transactions.
  ///
  /// The transactions are rewritten first and the contract is deleted last.
  /// Each write is its own local transaction, so an interruption can only
  /// leave a contract whose transactions are already ordinary. Running the
  /// conversion again finishes the job: the principal is found through
  /// `principalTransactionId`, which does not depend on `origin_id`.
  Future<void> _convertToTransactions(String debtId) async {
    final debt = await localDataSource.findDebtById(debtId);
    if (debt == null) {
      throw MessageFailure(message: 'Debt not found.');
    }
    await _ensureCanManageContract(
      debt,
      failureMessage: 'Only the creator can update this debt for now.',
    );

    final currentUserId = _currentUserId ?? '';
    final transactions = await _debtTransactionsToConvert(debt);
    // The backend only lets an owner edit a transaction. A repayment recorded
    // by the other party cannot be rewritten from here, and leaving it as a
    // debt row after the contract is gone would orphan it.
    if (transactions.any((transaction) => transaction.uid != currentUserId)) {
      throw MessageFailure(
        message: 'This debt has repayments recorded by someone else.',
      );
    }

    final friends = await Repository().localGet<FriendsModel>();
    final myIds = participantIdentityService.currentUserParticipantIds(
      currentUserId: currentUserId,
      friends: friends,
    );
    final iAmLender = myIds.contains(debt.lenderId);
    const conversion = DebtConversionService();

    for (final transaction in transactions) {
      final type = conversion.ordinaryType(
        transaction: transaction,
        myIds: myIds,
        iAmLender: iAmLender,
        isRepayment: transaction.tid != debt.principalTransactionId,
      );
      await Repository().upsert<TransactionModel>(
        conversion.asOrdinary(transaction, type),
      );
    }
    await localDataSource.deleteDebt(debtId);
  }

  Future<List<TransactionModel>> _debtTransactionsToConvert(
    DebtModel debt,
  ) async {
    final byTid = <String, TransactionModel>{};
    for (final transaction in await _findLinkedTransactions(
      debt.debtId ?? '',
    )) {
      byTid[transaction.tid ?? ''] = transaction;
    }
    final principal = await _findTransactionById(debt.principalTransactionId);
    if (principal != null) {
      byTid[principal.tid ?? ''] = principal;
    }
    return byTid.values.toList(growable: false);
  }
}

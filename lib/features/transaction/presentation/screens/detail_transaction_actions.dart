part of 'detail_transaction_screen.dart';

extension on _DetailTransactionScreenState {
  Widget _buildEditView(BuildContext context, TransactionEntity detail) {
    if (detail.type == TransactionTypes.walletTransferCode) {
      return WalletTransferEdit(transfer: detail);
    }
    final linkedPlan = _linkedPlan(context, detail);
    final editForm = TransactionTypes.isIncomeType(detail.type)
        ? IncomeForm(
            user: widget.transaction.user,
            friends: widget.transaction.friends,
            initialTransaction: detail,
            linkedPlan: linkedPlan,
            onCompleted: () => Navigator.of(context).maybePop(),
          )
        : ExpenseForm(
            user: widget.transaction.user,
            friends: widget.transaction.friends,
            initialTransaction: detail,
            linkedPlan: linkedPlan,
            onCompleted: () => Navigator.of(context).maybePop(),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          context.l10n.transactionEditTitle,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        AppDimens.spacerMedium,
        editForm,
      ],
    );
  }

  Future<void> _confirmDebtDelete(BuildContext context, DebtModel debt) async {
    confirmDelete(
      context,
      title: context.l10n.debtDeleteConfirmTitle,
      description: context.l10n.debtDeleteConfirmDescription,
      onConfirm: () {
        context.read<DebtBloc>().add(DeleteDebtRequested(debt.debtId ?? ''));
      },
    );
  }

  void _onTransactionStateChanged(
    BuildContext context,
    TransactionState state,
  ) {
    if (state is TransactionDeleted) {
      _runAfterFrame(() {
        NotificationHelper.showSuccessNotification(
          context,
          context.l10n.transactionDeletedSuccess,
        );
        Navigator.of(context).maybePop();
      });
      return;
    }

    if (state is TransactionError) {
      _runAfterFrame(() {
        NotificationHelper.showFailureNotification(
          context,
          localizeRuntimeMessage(context, state.failure.message),
        );
      });
    }
  }

  void _onDebtStateChanged(BuildContext context, DebtState state) {
    if (state is DebtActionSuccess) {
      final message = switch (state.message) {
        'Debt contract updated.' => context.l10n.debtUpdatedSuccess,
        'Debt contract deleted.' => context.l10n.debtDeletedSuccess,
        'Debt contract converted.' => context.l10n.debtConvertedSuccess,
        _ => state.message,
      };
      _runAfterFrame(() {
        NotificationHelper.showSuccessNotification(context, message);
        Navigator.of(context).maybePop();
      });
      return;
    }

    if (state is DebtActionFailure) {
      _runAfterFrame(() {
        NotificationHelper.showFailureNotification(
          context,
          localizeRuntimeMessage(context, state.message),
        );
      });
    }
  }

  String _resolveCounterpartyName(DebtModel debt) {
    final currentUserId = widget.transaction.user.uid;
    final currentUserName = widget.transaction.user.username;
    final partyId = debt.lenderId == currentUserId
        ? debt.borrowerId
        : debt.lenderId;
    if (partyId == currentUserId) {
      return currentUserName;
    }

    for (final friend in widget.transaction.friends) {
      if (friend.sid == partyId || friend.uid == partyId) {
        return friend.username;
      }
    }

    return partyId;
  }

  void _runAfterFrame(VoidCallback action) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      action();
    });
  }
}

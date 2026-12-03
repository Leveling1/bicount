part of '../expense_form.dart';

extension _ExpenseFormExecution on _ExpenseFormState {
  /// A subscription starts automatic, any other recurring expense starts
  /// waiting for confirmation. The user can change either.
  int _defaultRecurringExecutionMode(int recurringTypeId) {
    return recurringTypeId == TransactionTypes.subscriptionCode
        ? AppExecutionMode.backendAutomatic
        : AppExecutionMode.manualConfirmation;
  }

  TransferFormExecutionControls _executionControls(BuildContext context) {
    final l10n = context.l10n;
    final isSubscription =
        _recurringTypeId == TransactionTypes.subscriptionCode;
    return TransferFormExecutionControls(
      requiresConfirmation: AppExecutionMode.requiresConfirmation(
        _recurringExecutionMode,
      ),
      reminderEnabled: _recurringReminderEnabled,
      confirmationTitle: isSubscription
          ? l10n.subscriptionConfirmBeforeCountingTitle
          : l10n.recurringExpenseConfirmBeforeCountingTitle,
      confirmationHelper: isSubscription
          ? l10n.subscriptionConfirmBeforeCountingHelper
          : l10n.recurringExpenseConfirmBeforeCountingHelper,
      reminderTitle: l10n.recurringExpenseReminderToggleTitle,
      reminderHelper: l10n.recurringExpenseReminderToggleHelper,
      automaticReminderHelper: l10n.recurringAutomaticReminderToggleHelper,
      onRequiresConfirmationChanged: (value) => _update(() {
        _recurringExecutionMode = value
            ? AppExecutionMode.manualConfirmation
            : AppExecutionMode.backendAutomatic;
      }),
      onReminderChanged: (value) => _update(() {
        _recurringReminderEnabled = value;
      }),
    );
  }

  int? get _selectedRecurringExecutionMode {
    if (!_isRecurring || _isDebt) {
      return null;
    }
    return _recurringExecutionMode;
  }

  bool? get _selectedRecurringReminderEnabled {
    if (_selectedRecurringExecutionMode == null) {
      return null;
    }
    return _recurringReminderEnabled;
  }
}

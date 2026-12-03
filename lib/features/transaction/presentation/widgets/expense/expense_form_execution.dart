part of '../expense_form.dart';

extension _ExpenseFormExecution on _ExpenseFormState {
  /// Subscriptions are always automatic, so only the other recurring
  /// expenses let the user choose between confirmation and automation.
  TransferFormExecutionControls? _executionControls(BuildContext context) {
    if (_recurringTypeId != TransactionTypes.otherRecurringExpenseCode) {
      return null;
    }

    final l10n = context.l10n;
    return TransferFormExecutionControls(
      requiresConfirmation: AppExecutionMode.requiresConfirmation(
        _recurringExecutionMode,
      ),
      reminderEnabled: _recurringReminderEnabled,
      confirmationTitle: l10n.recurringExpenseConfirmBeforeCountingTitle,
      confirmationHelper: l10n.recurringExpenseConfirmBeforeCountingHelper,
      reminderTitle: l10n.recurringExpenseReminderToggleTitle,
      reminderHelper: l10n.recurringExpenseReminderToggleHelper,
      onRequiresConfirmationChanged: (value) => _update(() {
        _recurringExecutionMode = value
            ? AppExecutionMode.manualConfirmation
            : AppExecutionMode.backendAutomatic;
        if (!value) {
          _recurringReminderEnabled = false;
        }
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
    if (_recurringTypeId == TransactionTypes.subscriptionCode) {
      return AppExecutionMode.backendAutomatic;
    }
    if (_recurringTypeId == TransactionTypes.otherRecurringExpenseCode) {
      return _recurringExecutionMode;
    }
    return null;
  }

  bool? get _selectedRecurringReminderEnabled {
    if (_selectedRecurringExecutionMode == null) {
      return null;
    }
    return _recurringReminderEnabled;
  }
}

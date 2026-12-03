part of '../income_form.dart';

extension _IncomeFormExecution on _IncomeFormState {
  TransferFormExecutionControls? _executionControls(BuildContext context) {
    if (_recurringTypeId != TransactionTypes.salaryCode) {
      return null;
    }

    final l10n = context.l10n;
    return TransferFormExecutionControls(
      requiresConfirmation: AppExecutionMode.requiresConfirmation(
        _recurringExecutionMode,
      ),
      reminderEnabled: _recurringReminderEnabled,
      confirmationTitle: l10n.salaryConfirmBeforeCountingTitle,
      confirmationHelper: l10n.salaryConfirmBeforeCountingHelper,
      reminderTitle: l10n.salaryReminderToggleTitle,
      reminderHelper: l10n.salaryReminderToggleHelper,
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
}

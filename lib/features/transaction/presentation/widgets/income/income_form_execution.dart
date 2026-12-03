part of '../income_form.dart';

extension _IncomeFormExecution on _IncomeFormState {
  TransferFormExecutionControls _executionControls(BuildContext context) {
    final l10n = context.l10n;
    final isSalary = _recurringTypeId == TransactionTypes.salaryCode;
    return TransferFormExecutionControls(
      requiresConfirmation: AppExecutionMode.requiresConfirmation(
        _recurringExecutionMode,
      ),
      reminderEnabled: _recurringReminderEnabled,
      confirmationTitle: isSalary
          ? l10n.salaryConfirmBeforeCountingTitle
          : l10n.otherIncomeConfirmBeforeCountingTitle,
      confirmationHelper: isSalary
          ? l10n.salaryConfirmBeforeCountingHelper
          : l10n.otherIncomeConfirmBeforeCountingHelper,
      reminderTitle: isSalary
          ? l10n.salaryReminderToggleTitle
          : l10n.recurringExpenseReminderToggleTitle,
      reminderHelper: isSalary
          ? l10n.salaryReminderToggleHelper
          : l10n.otherIncomeReminderToggleHelper,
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
}

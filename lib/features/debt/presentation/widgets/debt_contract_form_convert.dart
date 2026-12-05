part of 'debt_contract_form.dart';

extension on _DebtContractFormState {
  /// The lender gave money away, so the debt becomes an expense. The borrower
  /// received it, so it becomes an income.
  Widget _buildConvertButton(BuildContext context) {
    final onConvert = widget.onConvert;
    if (onConvert == null) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final label = widget.isLender
        ? l10n.debtConvertToExpense
        : l10n.debtConvertToIncome;
    return Padding(
      padding: const EdgeInsets.only(top: AppDimens.spacingMedium),
      child: CustomOutlinedButton(
        text: label,
        loading: widget.isLoading,
        onPressed: () => confirmDelete(
          context,
          title: label,
          description: widget.isLender
              ? l10n.debtConvertExpenseDescription
              : l10n.debtConvertIncomeDescription,
          cta: l10n.debtConvertConfirmCta,
          onConfirm: onConvert,
        ),
      ),
    );
  }
}

import 'package:bicount/core/widgets/wallet_corner_theme.dart';
import 'package:bicount/core/constants/backend_environment.dart';
import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:bicount/core/themes/app_dimens.dart';
import 'package:bicount/core/utils/date_format_utils.dart';
import 'package:bicount/core/utils/form_date_utils.dart';
import 'package:bicount/core/utils/number_format_utils.dart';
import 'package:bicount/core/widgets/custom_amount_field.dart';
import 'package:bicount/core/widgets/details_card.dart';
import 'package:bicount/features/planned_payments/domain/entities/transaction_occurrence_entity.dart';
import 'package:bicount/features/planned_payments/presentation/widgets/transaction_occurrence_date_field.dart';
import 'package:bicount/features/planned_payments/presentation/widgets/transaction_status_badge.dart';
import 'package:bicount/features/wallet/presentation/widgets/wallet_picker.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/custom_button.dart';

class TransactionOccurrenceSheet extends StatefulWidget {
  const TransactionOccurrenceSheet({
    super.key,
    required this.occurrence,
    required this.isLoading,
    required this.onConfirmPressed,
    required this.onAutomaticModePressed,
  });

  final TransactionOccurrenceEntity occurrence;
  final bool isLoading;
  final void Function(
    double confirmedAmount,
    String confirmedCurrency,
    String? walletId,
    DateTime receivedDate,
  )
  onConfirmPressed;
  final void Function(
    double confirmedAmount,
    String confirmedCurrency,
    String? walletId,
    DateTime receivedDate,
  )
  onAutomaticModePressed;

  @override
  State<TransactionOccurrenceSheet> createState() =>
      _TransactionOccurrenceSheetState();
}

class _TransactionOccurrenceSheetState
    extends State<TransactionOccurrenceSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _currencyController;
  late final TextEditingController _dateController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.occurrence.amount.toStringAsFixed(2).replaceAll('.', ','),
    );
    _currencyController = TextEditingController(
      text: widget.occurrence.currency,
    );
    _dateController = TextEditingController(
      text: formatedDateTimeNumericFullYear(DateTime.now()),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _currencyController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  double? _parseAmount() {
    final rawValue = _amountController.text.trim();
    if (rawValue.isEmpty) {
      return null;
    }
    return double.tryParse(rawValue.replaceAll(' ', '').replaceAll(',', '.'));
  }

  String? _walletId;

  void _submit(void Function(double, String, String?, DateTime) callback) {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final amount = _parseAmount();
    if (amount == null || amount <= 0) {
      return;
    }
    final currency = _currencyController.text.trim().toUpperCase();
    if (currency.isEmpty) {
      return;
    }
    final receivedDate = parseFormDate(_dateController.text);
    if (receivedDate == null) {
      return;
    }
    callback(amount, currency, _walletId, receivedDate);
  }

  @override
  Widget build(BuildContext context) {
    final occurrence = widget.occurrence;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            occurrence.source,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: AppDimens.spacingSmall),
          TransactionStatusBadge(
            label: context.salaryOccurrenceStateLabel(
              occurrence.state,
              isExpense: occurrence.isExpense,
            ),
            color: Theme.of(context).primaryColor,
          ),
          DetailsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  NumberFormatUtils.formatCurrency(
                    occurrence.amount,
                    currencyCode: occurrence.currency,
                  ),
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppDimens.spacingSmall),
                Text(
                  context.l10n.salaryExpectedOn(
                    formatDate(occurrence.expectedDate),
                  ),
                ),
                if (occurrence.receivedDate != null) ...[
                  const SizedBox(height: AppDimens.spacingExtraSmall),
                  Text(
                    context.occurrencePaidOn(
                      occurrence.isExpense,

                      formatDate(occurrence.receivedDate!),
                    ),
                  ),
                ],
                if (occurrence.note?.isNotEmpty ?? false) ...[
                  const SizedBox(height: AppDimens.spacingSmall),
                  Text(occurrence.note!),
                ],
              ],
            ),
          ),
          if (occurrence.needsAttention && occurrence.requiresConfirmation) ...[
            const SizedBox(height: AppDimens.spacingMedium),
            Text(
              context.l10n.commonAmount,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppDimens.spacingSmall),
            SimpleAmountField(
              amount: _amountController,
              currency: _currencyController,
              hintText: occurrence.amount
                  .toStringAsFixed(2)
                  .replaceAll('.', ','),
            ),
            const SizedBox(height: AppDimens.spacingSmall),
            Text(
              occurrence.isExpense
                  ? context.l10n.plannedExpenseSetExactAmountPaid
                  : context.l10n.transactionSetExactAmountReceived,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (BackendEnvironment.walletsEnabled) ...[
              AppDimens.spacerMedium,
              WalletCornerTheme(
                child: WalletPicker(
                  label: occurrence.isExpense
                      ? context.l10n.walletFrom
                      : context.l10n.walletTo,
                  useSharedMenu: true,
                  value:
                      _walletId ??
                      (occurrence.isExpense
                          ? occurrence.recurringTransfert.senderWalletId
                          : occurrence.recurringTransfert.beneficiaryWalletId),
                  onChanged: (id) => setState(() => _walletId = id),
                ),
              ),
            ],
            AppDimens.spacerMedium,
            TransactionOccurrenceDateField(
              controller: _dateController,
              isExpense: occurrence.isExpense,
            ),
            const SizedBox(height: AppDimens.spacingMedium),
            CustomButton(
              text: occurrence.isExpense
                  ? context.l10n.plannedExpenseConfirmPaymentCta
                  : context.l10n.salaryConfirmPaymentCta,
              onPressed: () => _submit(widget.onConfirmPressed),
              loading: widget.isLoading,
            ),
            const SizedBox(height: AppDimens.spacingSmall),
            CustomOutlinedButton(
              onPressed: () => _submit(widget.onAutomaticModePressed),
              text: occurrence.isExpense
                  ? context.l10n.plannedExpenseKeepAutomaticCta
                  : context.l10n.salaryKeepAutomaticCta,
              loading: widget.isLoading,
            ),
            const SizedBox(height: AppDimens.spacingSmall),
            Text(
              occurrence.remindersEnabled
                  ? (occurrence.isExpense
                        ? context.l10n.plannedExpenseAutomaticModeHelper
                        : context.l10n.salaryAutomaticModeHelper)
                  : (occurrence.isExpense
                        ? context.l10n.plannedExpenseReminderDisabledHelper
                        : context.l10n.salaryReminderDisabledHelper),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          AppDimens.spacerMedium,
        ],
      ),
    );
  }
}

import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:bicount/core/themes/app_dimens.dart';
import 'package:bicount/core/widgets/custom_amount_field.dart';
import 'package:flutter/material.dart';

class WalletTransferAmountField extends StatelessWidget {
  const WalletTransferAmountField({
    super.key,
    required this.amount,
    required this.currency,
    required this.valueOf,
  });

  final TextEditingController amount;
  final TextEditingController currency;
  final double? Function() valueOf;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FormField<double>(
      validator: (_) {
        final value = valueOf();
        return value == null || !value.isFinite || value < .01
            ? context.l10n.validationAmountGreaterThanZero
            : null;
      },
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.spacingExtraSmall,
        children: [
          CustomAmountField(amount: amount, currency: currency),
          if (field.errorText case final error?)
            Text(
              error,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
        ],
      ),
    );
  }
}

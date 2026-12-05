import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:bicount/core/themes/app_dimens.dart';
import 'package:bicount/core/widgets/custom_form_date_field.dart';
import 'package:flutter/material.dart';

/// Day the user actually received or paid an occurrence. Today by default and
/// never in the future: a confirmation records money that already moved.
class TransactionOccurrenceDateField extends StatelessWidget {
  const TransactionOccurrenceDateField({
    super.key,
    required this.controller,
    required this.isExpense,
  });

  final TextEditingController controller;
  final bool isExpense;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = isExpense
        ? l10n.occurrencePaidDateLabel
        : l10n.occurrenceReceivedDateLabel;
    final today = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppDimens.spacingSmall),
        CustomFormDateField(
          controller: controller,
          hintText: label,
          initialDate: today,
          lastDate: today,
          validator: (date) {
            if (date == null) {
              return l10n.validationFieldRequired;
            }
            final endOfToday = DateTime(today.year, today.month, today.day + 1);
            return date.isBefore(endOfToday)
                ? null
                : l10n.occurrenceDateInFuture;
          },
        ),
      ],
    );
  }
}

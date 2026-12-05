import 'package:bicount/core/constants/subscription_const.dart';
import 'package:bicount/core/constants/transaction_types.dart';
import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:bicount/core/themes/app_dimens.dart';
import 'package:bicount/core/widgets/custom_choice_chip.dart';
import 'package:flutter/material.dart';

/// Frequency chips of a recurring plan. A null [onChanged] locks them.
class TransferFormFrequencySelector extends StatelessWidget {
  const TransferFormFrequencySelector({
    super.key,
    required this.selected,
    this.onChanged,
  });

  final int selected;
  final ValueChanged<int>? onChanged;

  static const _frequencies = [
    Frequency.weekly,
    Frequency.monthly,
    Frequency.quarterly,
    Frequency.yearly,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.recurringFrequencyLabel,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Wrap(
          spacing: AppDimens.spacingSmall,
          children: _frequencies.map((freq) {
            final isSelected = freq == selected;
            return CustomChoiceChip(
              label: context.frequencyLabel(freq),
              selected: isSelected,
              onSelected: onChanged == null ? null : (_) => onChanged!(freq),
            );
          }).toList(),
        ),
      ],
    );
  }
}

/// Plan type chips. Hidden when only one type is possible.
class TransferFormTypeSelector extends StatelessWidget {
  const TransferFormTypeSelector({
    super.key,
    required this.selected,
    required this.options,
    this.onChanged,
  });

  final int selected;
  final List<int> options;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    if (options.length <= 1) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.recurringTypeLabel,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Wrap(
          spacing: AppDimens.spacingSmall,
          children: options.map((typeId) {
            return CustomChoiceChip(
              label: TransactionTypes.typeLabel(context, typeId),
              selected: typeId == selected,
              onSelected: onChanged == null ? null : (_) => onChanged!(typeId),
            );
          }).toList(),
        ),
      ],
    );
  }
}

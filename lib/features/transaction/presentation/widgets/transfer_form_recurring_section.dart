import 'package:bicount/core/animations/bicount_pressable.dart';
import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:bicount/core/themes/app_dimens.dart';
import 'package:bicount/features/transaction/presentation/widgets/transfer_form_execution_section.dart';
import 'package:bicount/features/transaction/presentation/widgets/transfer_form_recurring_selectors.dart';
import 'package:flutter/material.dart';

/// Recurring toggle + animated frequency / type selectors shared by both
/// expense and income forms.
class TransferFormRecurringSection extends StatelessWidget {
  const TransferFormRecurringSection({
    super.key,
    required this.isRecurring,
    required this.frequency,
    required this.recurringTypeId,
    required this.typeOptions,
    required this.onRecurringChanged,
    required this.onFrequencyChanged,
    required this.onTypeChanged,
    required this.subtitle,
    this.enabled = true,
    this.executionControls,
  });

  final bool isRecurring;
  final int frequency;
  final int recurringTypeId;
  final List<int> typeOptions;
  final ValueChanged<bool> onRecurringChanged;
  final ValueChanged<int> onFrequencyChanged;
  final ValueChanged<int> onTypeChanged;
  final String subtitle;

  /// False shows the switch and every option read-only, as for an
  /// occurrence of an existing plan.
  final bool enabled;

  /// Execution-mode switches. Null when the plan type has a fixed mode.
  final TransferFormExecutionControls? executionControls;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BicountPressable.control(
          enabled: enabled,
          child: SwitchListTile.adaptive(
            value: isRecurring,
            onChanged: enabled ? (v) => onRecurringChanged(v) : null,
            title: Text(
              context.l10n.recurringToggleTitle,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            subtitle: Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: isRecurring
              ? _RecurringOptions(
                  enabled: enabled,
                  frequency: frequency,
                  recurringTypeId: recurringTypeId,
                  executionControls: executionControls,
                  typeOptions: typeOptions,
                  onFrequencyChanged: onFrequencyChanged,
                  onTypeChanged: onTypeChanged,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _RecurringOptions extends StatelessWidget {
  const _RecurringOptions({
    required this.enabled,
    required this.frequency,
    required this.recurringTypeId,
    required this.typeOptions,
    required this.onFrequencyChanged,
    required this.onTypeChanged,
    this.executionControls,
  });

  final bool enabled;
  final int frequency;
  final int recurringTypeId;
  final List<int> typeOptions;
  final ValueChanged<int> onFrequencyChanged;
  final ValueChanged<int> onTypeChanged;
  final TransferFormExecutionControls? executionControls;

  @override
  Widget build(BuildContext context) {
    final controls = executionControls;

    return Padding(
      padding: const EdgeInsets.only(top: AppDimens.paddingSmall),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TransferFormFrequencySelector(
            selected: frequency,
            onChanged: enabled ? onFrequencyChanged : null,
          ),
          AppDimens.spacerMedium,
          TransferFormTypeSelector(
            selected: recurringTypeId,
            options: typeOptions,
            onChanged: enabled ? onTypeChanged : null,
          ),
          if (controls != null) ...[
            AppDimens.spacerMedium,
            TransferFormExecutionSection(controls: controls, enabled: enabled),
          ],
        ],
      ),
    );
  }
}

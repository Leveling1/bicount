import 'package:bicount/core/animations/bicount_pressable.dart';
import 'package:flutter/material.dart';

/// Copy and state of the "confirm each occurrence" and "remind me" switches
/// shown for a recurring plan whose execution mode the user can pick.
class TransferFormExecutionControls {
  const TransferFormExecutionControls({
    required this.requiresConfirmation,
    required this.reminderEnabled,
    required this.onRequiresConfirmationChanged,
    required this.onReminderChanged,
    required this.confirmationTitle,
    required this.confirmationHelper,
    required this.reminderTitle,
    required this.reminderHelper,
    required this.automaticReminderHelper,
  });

  final bool requiresConfirmation;
  final bool reminderEnabled;
  final ValueChanged<bool> onRequiresConfirmationChanged;
  final ValueChanged<bool> onReminderChanged;
  final String confirmationTitle;
  final String confirmationHelper;
  final String reminderTitle;
  final String reminderHelper;

  /// Reminder helper when the occurrence is recorded without confirmation.
  final String automaticReminderHelper;
}

class TransferFormExecutionSection extends StatelessWidget {
  const TransferFormExecutionSection({
    super.key,
    required this.controls,
    this.enabled = true,
  });

  final TransferFormExecutionControls controls;

  /// False shows both switches read-only.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        BicountPressable.control(
          enabled: enabled,
          child: SwitchListTile.adaptive(
            value: controls.requiresConfirmation,
            onChanged: enabled ? controls.onRequiresConfirmationChanged : null,
            title: Text(
              controls.confirmationTitle,
              style: textTheme.bodyMedium,
            ),
            subtitle: Text(
              controls.confirmationHelper,
              style: textTheme.bodySmall,
            ),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        BicountPressable.control(
          enabled: enabled,
          child: SwitchListTile.adaptive(
            value: controls.reminderEnabled,
            onChanged: enabled ? controls.onReminderChanged : null,
            title: Text(controls.reminderTitle, style: textTheme.bodyMedium),
            subtitle: Text(
              controls.requiresConfirmation
                  ? controls.reminderHelper
                  : controls.automaticReminderHelper,
              style: textTheme.bodySmall,
            ),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}

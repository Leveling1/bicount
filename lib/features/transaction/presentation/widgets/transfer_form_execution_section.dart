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
  });

  final bool requiresConfirmation;
  final bool reminderEnabled;
  final ValueChanged<bool> onRequiresConfirmationChanged;
  final ValueChanged<bool> onReminderChanged;
  final String confirmationTitle;
  final String confirmationHelper;
  final String reminderTitle;
  final String reminderHelper;
}

class TransferFormExecutionSection extends StatelessWidget {
  const TransferFormExecutionSection({super.key, required this.controls});

  final TransferFormExecutionControls controls;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        BicountPressable.control(
          child: SwitchListTile.adaptive(
            value: controls.requiresConfirmation,
            onChanged: controls.onRequiresConfirmationChanged,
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
        if (controls.requiresConfirmation)
          BicountPressable.control(
            child: SwitchListTile.adaptive(
              value: controls.reminderEnabled,
              onChanged: controls.onReminderChanged,
              title: Text(controls.reminderTitle, style: textTheme.bodyMedium),
              subtitle: Text(
                controls.reminderHelper,
                style: textTheme.bodySmall,
              ),
              contentPadding: EdgeInsets.zero,
            ),
          ),
      ],
    );
  }
}

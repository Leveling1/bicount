import 'package:bicount/core/animations/bicount_pressable.dart';
import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:flutter/material.dart';

class PlannedPaymentsErrorState extends StatelessWidget {
  const PlannedPaymentsErrorState({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: BicountPressable.button(
        builder: (statesController) => FilledButton(
          statesController: statesController,
          onPressed: onRetry,
          child: Text(context.l10n.commonRetry),
        ),
      ),
    );
  }
}

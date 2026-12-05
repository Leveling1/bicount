import 'package:bicount/core/animations/bicount_pressable.dart';
import 'package:flutter/material.dart';

class CustomChoiceChip extends StatelessWidget {
  const CustomChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;

  /// Null shows the chip disabled.
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) {
    return BicountPressable.control(
      enabled: onSelected != null,
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: onSelected,
        backgroundColor: Theme.of(context).cardColor,
        selectedColor: Theme.of(context).primaryColor,
        side: BorderSide.none,
      ),
    );
  }
}

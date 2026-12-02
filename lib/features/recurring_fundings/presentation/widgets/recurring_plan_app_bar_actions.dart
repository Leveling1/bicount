import 'package:bicount/core/themes/app_dimens.dart';
import 'package:bicount/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:super_tooltip/super_tooltip.dart';

/// Menu opened from a real [CustomIconButton], so the icon keeps the exact
/// shape, fill and press feedback of the other app bar buttons.
class RecurringPlanMenuButton<T> extends StatefulWidget {
  const RecurringPlanMenuButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.itemBuilder,
    required this.onSelected,
  });

  final IconData icon;
  final String tooltip;
  final PopupMenuItemBuilder<T> itemBuilder;
  final PopupMenuItemSelected<T> onSelected;

  @override
  State<RecurringPlanMenuButton<T>> createState() =>
      _RecurringPlanMenuButtonState<T>();
}

class _RecurringPlanMenuButtonState<T>
    extends State<RecurringPlanMenuButton<T>> {
  final _menuKey = GlobalKey<PopupMenuButtonState<T>>();

  @override
  Widget build(BuildContext context) {
    // Disabled on purpose: the CustomIconButton owns the tap and opens the menu
    // itself, so the popup's own ink never paints behind it.
    return PopupMenuButton<T>(
      key: _menuKey,
      enabled: false,
      padding: EdgeInsets.zero,
      itemBuilder: widget.itemBuilder,
      onSelected: widget.onSelected,
      child: CustomIconButton(
        icon: widget.icon,
        onPressed: () => _menuKey.currentState?.showButtonMenu(),
      ),
    );
  }
}

/// Info tooltip opened from a real [CustomIconButton].
class RecurringPlanInfoButton extends StatefulWidget {
  const RecurringPlanInfoButton({super.key, required this.text});

  final String text;

  @override
  State<RecurringPlanInfoButton> createState() =>
      _RecurringPlanInfoButtonState();
}

class _RecurringPlanInfoButtonState extends State<RecurringPlanInfoButton> {
  final _controller = SuperTooltipController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SuperTooltip(
      controller: _controller,
      interactionConfig: const InteractionConfiguration(showOnTap: false),
      style: TooltipStyle(
        backgroundColor: theme.cardColor,
        borderRadius: AppDimens.borderRadiusLarge,
        shadowColor: Colors.black26,
        shadowBlurRadius: AppSizes.dp20,
      ),
      content: Text(widget.text, style: theme.textTheme.bodyMedium),
      child: CustomIconButton(
        icon: Icons.info_outlined,
        onPressed: _controller.showTooltip,
      ),
    );
  }
}

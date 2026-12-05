import 'package:bicount/core/themes/app_dimens.dart';
import 'package:bicount/core/utils/number_format_utils.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// The touched point of the cashflow chart, in plot-area pixels.
typedef CashflowTouch = ({double x, double value});

/// Keeps fl_chart's touch indicator but hides its tooltip, which is always
/// painted as a circular rounded rectangle. [CashflowTooltipLayer] shows the
/// value in the app's rounded superellipse instead.
LineTouchData cashflowTouchData(ValueNotifier<CashflowTouch?> touch) {
  return LineTouchData(
    touchTooltipData: LineTouchTooltipData(
      getTooltipColor: (_) => Colors.transparent,
      getTooltipItems: (spots) => [for (final _ in spots) null],
    ),
    touchCallback: (event, response) {
      final spot = response?.lineBarSpots?.firstOrNull;
      touch.value = !event.isInterestedForInteractions || spot == null
          ? null
          : (x: response!.touchLocation.dx, value: spot.y);
    },
  );
}

class CashflowTooltipLayer extends StatelessWidget {
  const CashflowTooltipLayer({
    super.key,
    required this.touch,
    required this.plotInsets,
    required this.child,
  });

  final ValueNotifier<CashflowTouch?> touch;

  /// Space reserved around the plot area by the axis titles.
  final EdgeInsets plotInsets;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: child),
        Positioned.fill(
          child: Padding(
            padding: plotInsets,
            child: IgnorePointer(
              child: LayoutBuilder(
                builder: (context, constraints) =>
                    ValueListenableBuilder<CashflowTouch?>(
                      valueListenable: touch,
                      builder: (context, current, _) {
                        if (current == null || constraints.maxWidth <= 0) {
                          return const SizedBox.shrink();
                        }
                        final position = (current.x / constraints.maxWidth)
                            .clamp(0.0, 1.0);
                        return Align(
                          alignment: Alignment(position * 2 - 1, -1),
                          child: _CashflowBubble(value: current.value),
                        );
                      },
                    ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CashflowBubble extends StatelessWidget {
  const _CashflowBubble({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.brightness == Brightness.dark
        ? Colors.black
        : Colors.white;
    return DecoratedBox(
      decoration:
          TooltipTheme.of(context).decoration ??
          ShapeDecoration(
            color: textColor == Colors.white
                ? Colors.grey[700]!.withValues(alpha: .9)
                : Colors.white.withValues(alpha: .9),
            shape: const RoundedSuperellipseBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(AppDimens.borderRadiusExtraSmall),
              ),
            ),
          ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.paddingSmall,
          vertical: AppDimens.paddingExtraSmall,
        ),
        child: Text(
          NumberFormatUtils.formatCurrency(value),
          style: theme.textTheme.bodySmall?.copyWith(
            color: textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

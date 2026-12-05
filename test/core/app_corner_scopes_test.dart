import 'package:bicount/core/animations/bicount_pressable.dart';
import 'package:bicount/core/themes/app_theme.dart';
import 'package:bicount/core/widgets/wallet/wallet_card_face.dart';
import 'package:bicount/core/widgets/wallet_corner_theme.dart';
import 'package:bicount/features/analysis/presentation/widgets/analysis_cashflow_tooltip.dart';
import 'package:bicount/l10n/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget app(Widget child) => MaterialApp(
    theme: AppTheme.lightTheme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Center(child: child)),
  );

  ShapeBorder? inkShape(WidgetTester tester, Finder within) => tester
      .widget<InkWell>(
        find.descendant(of: within, matching: find.byType(InkWell)).first,
      )
      .customBorder;

  testWidgets('wallet surfaces use the app corners, card faces keep theirs', (
    tester,
  ) async {
    const surface = Key('surface');
    await tester.pumpWidget(
      app(
        WalletCornerTheme(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BicountPressable(
                key: surface,
                onTap: () {},
                borderRadius: BorderRadius.circular(12),
                child: const SizedBox.square(dimension: 40),
              ),
              SizedBox(
                width: 159,
                height: 100,
                child: WalletCardFace(
                  wallet: null,
                  showDetails: false,
                  onTap: () {},
                ),
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      inkShape(tester, find.byKey(surface)),
      isA<RoundedSuperellipseBorder>(),
    );
    expect(
      inkShape(tester, find.byType(WalletCardFace)),
      isA<RoundedRectangleBorder>(),
    );
  });

  test('the cashflow chart hides its circular built-in tooltip', () {
    final touch = ValueNotifier<CashflowTouch?>(null);
    addTearDown(touch.dispose);
    final spot = LineBarSpot(LineChartBarData(), 0, const FlSpot(0, 12));
    final items = cashflowTouchData(
      touch,
    ).touchTooltipData.getTooltipItems([spot, spot]);
    expect(items, [null, null]);
  });

  testWidgets('the cashflow value shows in a rounded superellipse', (
    tester,
  ) async {
    final touch = ValueNotifier<CashflowTouch?>(null);
    addTearDown(touch.dispose);
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 300,
          height: 200,
          child: CashflowTooltipLayer(
            touch: touch,
            plotInsets: const EdgeInsets.only(left: 48, bottom: 30),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
    expect(find.byType(Text), findsNothing);

    touch.value = (x: 120, value: 2500);
    await tester.pump();
    final bubble = tester.widget<DecoratedBox>(
      find.ancestor(of: find.byType(Text), matching: find.byType(DecoratedBox)),
    );
    expect(
      (bubble.decoration as ShapeDecoration).shape,
      isA<RoundedSuperellipseBorder>(),
    );

    touch.value = null;
    await tester.pump();
    expect(find.byType(Text), findsNothing);
  });
}

part of 'home_wallet_transition_test.dart';

/// From the open wallets, a forward swipe carries on to the next page
/// (Analysis), like the other pages of the shell.
void _nextPageTests() {
  const preview = Key('wallet preview');

  Future<ValueNotifier<int>> openWallets(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(410, 860);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final selectedTab = ValueNotifier(0);
    addTearDown(selectedTab.dispose);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => MainBloc(_MainRepository())),
            BlocProvider(
              create: (_) =>
                  WalletBloc(_WalletRepository())..add(const WatchWallets()),
            ),
          ],
          child: ValueListenableBuilder(
            valueListenable: selectedTab,
            builder: (context, index, _) => HomeWalletTransition(
              onOpenWalletTransactions: (_) {},
              enabled: index == 0,
              hasSharedContainer: true,
              selectedIndex: index,
              onSelectTab: (_) {},
              onSelectCoveredTab: (tab) => selectedTab.value = tab,
              builder: (openWallets) => Scaffold(
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    Center(
                      child: Text(
                        index == 0 ? 'Dashboard' : 'Analysis content',
                      ),
                    ),
                    Positioned(
                      top: 130,
                      right: 0,
                      width: HomeWalletPreview.width,
                      height: 170,
                      child: HomeWalletPreview(
                        key: preview,
                        onOpen: openWallets,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(preview));
    await tester.pumpAndSettle();
    expect(find.byType(WalletScreen), findsOneWidget);
    return selectedTab;
  }

  testWidgets('a forward drag on the wallets opens Analysis', (tester) async {
    final selectedTab = await openWallets(tester);
    final drag = await tester.startGesture(const Offset(330, 500));
    await drag.moveBy(const Offset(-60, 0));
    await tester.pump();
    await drag.moveBy(const Offset(-180, 0));
    await tester.pump();
    await drag.up();
    await tester.pumpAndSettle();
    expect(selectedTab.value, 1);
    expect(find.text('Analysis content'), findsOneWidget);
    expect(find.byType(WalletScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Analysis follows the finger and returns on a short release', (
    tester,
  ) async {
    final selectedTab = await openWallets(tester);
    final start = tester.getTopLeft(find.byType(WalletScreen)).dx;
    final drag = await tester.startGesture(const Offset(330, 500));
    await drag.moveBy(const Offset(-30, 0));
    await tester.pump();
    await drag.moveBy(const Offset(-60, 0));
    await tester.pump();
    final shifted = tester.getTopLeft(find.byType(WalletScreen)).dx;
    expect(shifted, lessThan(start - 40));
    expect(shifted, greaterThan(start - 410));
    expect(selectedTab.value, 1);
    expect(find.text('Analysis content'), findsOneWidget);
    final analysisX = tester.getCenter(find.text('Analysis content')).dx;
    expect(analysisX, greaterThan(205));
    await drag.moveBy(const Offset(-40, 0));
    await tester.pump();
    expect(
      tester.getCenter(find.text('Analysis content')).dx,
      lessThan(analysisX),
    );

    await drag.up();
    await tester.pumpAndSettle();
    expect(selectedTab.value, 0);
    expect(find.byType(WalletScreen), findsOneWidget);
    expect(tester.getTopLeft(find.byType(WalletScreen)).dx, start);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a short forward pull keeps the wallets open', (tester) async {
    final selectedTab = await openWallets(tester);
    final drag = await tester.startGesture(const Offset(330, 500));
    await drag.moveBy(const Offset(-25, 0));
    await tester.pump();
    await drag.moveBy(const Offset(-20, 0));
    await tester.pump(const Duration(milliseconds: 600));
    await drag.up();
    await tester.pumpAndSettle();
    expect(selectedTab.value, 0);
    expect(find.byType(WalletScreen), findsOneWidget);
  });

  testWidgets('a backward drag on the wallets still returns Home', (
    tester,
  ) async {
    final selectedTab = await openWallets(tester);
    await tester.dragFrom(const Offset(40, 550), const Offset(320, 0));
    await tester.pumpAndSettle();
    expect(selectedTab.value, 0);
    expect(find.byType(WalletScreen), findsNothing);
    expect(find.text('Dashboard'), findsOneWidget);
  });
}

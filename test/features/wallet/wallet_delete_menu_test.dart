import 'package:bicount/core/constants/backend_environment.dart';
import 'package:bicount/core/themes/app_theme.dart';
import 'package:bicount/features/currency/domain/entities/currency_config_entity.dart';
import 'package:bicount/features/currency/presentation/bloc/currency_cubit.dart';
import 'package:bicount/features/wallet/data/models/wallet_model.dart';
import 'package:bicount/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:bicount/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:bicount/features/wallet/presentation/screens/wallet_screen.dart';
import 'package:bicount/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _CurrencyCubit extends Cubit<CurrencyState> implements CurrencyCubit {
  _CurrencyCubit()
    : super(CurrencyState(config: CurrencyConfigEntity.fallback()));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _WalletRepository implements WalletRepository {
  static const principal = WalletModel(
    id: 'principal',
    ownerUid: 'user',
    name: 'Principal',
    createdAt: '-',
    isDefault: true,
  );
  static const bank = WalletModel(
    id: 'bank',
    ownerUid: 'user',
    name: 'Bank',
    createdAt: '-',
  );

  final deleted = <String>[];

  @override
  Stream<List<WalletModel>> watch() => Stream.value(const [principal, bank]);

  @override
  Future<List<WalletBalance>> balances() async => [];

  @override
  Future<void> delete(WalletModel wallet) async => deleted.add(wallet.id);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _WalletRepository repository;

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    repository = _WalletRepository();
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<CurrencyCubit>(create: (_) => _CurrencyCubit()),
          BlocProvider(
            create: (_) => WalletBloc(repository)..add(const WatchWallets()),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: WalletScreen(onOpenTransactions: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder card(String id) => find.byKey(ValueKey(id));

  testWidgets('a long press offers deletion and asks before deleting', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.longPress(card('bank'));
    await tester.pumpAndSettle();
    expect(find.text('Delete wallet'), findsOneWidget);

    await tester.tap(find.text('Delete wallet'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this wallet?'), findsOneWidget);
    expect(repository.deleted, isEmpty);

    await tester.tap(find.text('Reject'));
    await tester.pumpAndSettle();
    expect(repository.deleted, isEmpty);

    await tester.longPress(card('bank'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete wallet'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete wallet'));
    await tester.pumpAndSettle();
    expect(repository.deleted, ['bank']);
  }, skip: !BackendEnvironment.walletsEnabled);

  testWidgets('the Principal wallet has no deletion menu', (tester) async {
    await pumpScreen(tester);
    await tester.longPress(card('principal'));
    await tester.pumpAndSettle();
    expect(find.text('Delete wallet'), findsNothing);
    expect(repository.deleted, isEmpty);
  }, skip: !BackendEnvironment.walletsEnabled);
}

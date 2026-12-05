import 'package:bicount/core/themes/app_theme.dart';
import 'package:bicount/core/widgets/custom_amount_field.dart';
import 'package:bicount/core/widgets/custom_button.dart';
import 'package:bicount/features/currency/domain/entities/currency_config_entity.dart';
import 'package:bicount/features/currency/presentation/bloc/currency_cubit.dart';
import 'package:bicount/features/transaction/domain/entities/transaction_entity.dart';
import 'package:bicount/features/wallet/data/models/wallet_model.dart';
import 'package:bicount/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:bicount/features/wallet/presentation/widgets/wallet_transfer_form.dart';
import 'package:bicount/features/wallet/presentation/widgets/wallet_transfer_form_helpers.dart';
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

class _Repository implements WalletRepository {
  final updates = <Map<String, Object?>>[];

  @override
  Future<void> updateTransfer({
    required String tid,
    required WalletModel from,
    required WalletModel to,
    required double amount,
    required String currency,
    required String title,
    required DateTime date,
  }) async => updates.add({
    'tid': tid,
    'from': from.id,
    'to': to.id,
    'amount': amount,
    'currency': currency,
    'title': title,
    'date': date,
  });

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _wallets = [
  WalletModel(
    id: 'principal',
    ownerUid: 'u',
    name: 'Principal',
    createdAt: '-',
    isDefault: true,
  ),
  WalletModel(id: 'cash', ownerUid: 'u', name: 'Cash', createdAt: '-'),
  WalletModel(id: 'bank', ownerUid: 'u', name: 'Bank', createdAt: '-'),
];

TransactionEntity _transfer({String name = 'Rent'}) => TransactionEntity(
  tid: 't1',
  gtid: 'g1',
  uid: 'u',
  name: name,
  type: 8,
  date: DateTime(2026, 11, 5, 14, 30),
  amount: 12.5,
  currency: 'USD',
  sender: 'u',
  beneficiary: 'u',
  note: '',
  senderWalletId: 'cash',
  beneficiaryWalletId: 'bank',
);

void main() {
  test('helpers resolve pointers, amount text and the date', () {
    expect(initialTransferWalletId(_wallets, null), 'principal');
    expect(initialTransferWalletId(_wallets, 'bank'), 'bank');
    expect(initialTransferWalletId(_wallets, 'gone'), isNull);
    expect(formatTransferAmount(12), '12');
    expect(formatTransferAmount(12.5), '12.5');
    final original = DateTime(2026, 11, 5, 14, 30);
    expect(resolveTransferDate('05/11/2026', original), original);
    final moved = resolveTransferDate('06/11/2026', original);
    expect((moved.year, moved.month, moved.day), (2026, 11, 6));
  });

  testWidgets('editing prefills the transfer and saves it in place', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repository = _Repository();
    await tester.pumpWidget(
      BlocProvider<CurrencyCubit>(
        create: (_) => _CurrencyCubit(),
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: SingleChildScrollView(
              child: WalletTransferForm(
                wallets: _wallets,
                repository: repository,
                initialTransfer: _transfer(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Edit transaction'), findsOneWidget);
    expect(find.text('05/11/2026'), findsOneWidget);
    expect(find.text('Rent'), findsOneWidget);
    final amountText = tester
        .widget<EditableText>(
          find.descendant(
            of: find.byType(AmountNumber),
            matching: find.byType(EditableText),
          ),
        )
        .controller
        .text;
    expect(amountText.replaceAll(',', '.'), startsWith('12.5'));

    await tester.tap(find.widgetWithText(CustomButton, 'Save'));
    await tester.pumpAndSettle();
    final saved = repository.updates.single;
    expect(saved['tid'], 't1');
    expect((saved['from'], saved['to']), ('cash', 'bank'));
    expect((saved['amount'], saved['currency']), (12.5, 'USD'));
    expect(saved['title'], 'Rent');
    expect(saved['date'], DateTime(2026, 11, 5, 14, 30));
  });

  testWidgets('a generated title keeps following the wallets', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repository = _Repository();
    await tester.pumpWidget(
      BlocProvider<CurrencyCubit>(
        create: (_) => _CurrencyCubit(),
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: SingleChildScrollView(
              child: WalletTransferForm(
                wallets: _wallets,
                repository: repository,
                initialTransfer: _transfer(name: 'Transfer from Cash to Bank'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // The title field stays empty and only shows the default as a hint.
    await tester.tap(find.widgetWithText(CustomButton, 'Save'));
    await tester.pumpAndSettle();
    expect(repository.updates.single['title'], 'Transfer from Cash to Bank');
  });
}

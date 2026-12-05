import 'package:bicount/core/utils/date_format_utils.dart';
import 'package:bicount/features/planned_payments/presentation/widgets/transaction_occurrence_date_field.dart';
import 'package:bicount/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<GlobalKey<FormState>> pumpField(
    WidgetTester tester,
    TextEditingController controller, {
    bool isExpense = false,
  }) async {
    final form = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Form(
            key: form,
            child: TransactionOccurrenceDateField(
              controller: controller,
              isExpense: isExpense,
            ),
          ),
        ),
      ),
    );
    return form;
  }

  testWidgets('shows today by default and accepts it', (tester) async {
    final controller = TextEditingController();
    final form = await pumpField(tester, controller);

    expect(controller.text, formatedDateTimeNumericFullYear(DateTime.now()));
    expect(find.text('Date received'), findsWidgets);
    expect(form.currentState!.validate(), isTrue);
  });

  testWidgets('labels an expense as a payment date', (tester) async {
    await pumpField(tester, TextEditingController(), isExpense: true);

    expect(find.text('Date paid'), findsWidgets);
  });

  testWidgets('rejects a future date', (tester) async {
    final controller = TextEditingController();
    final form = await pumpField(tester, controller);
    final future = DateTime.now().add(const Duration(days: 10));

    controller.text = formatedDateTimeNumericFullYear(future);
    await tester.pump();

    expect(form.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('The date cannot be in the future.'), findsOneWidget);
  });
}

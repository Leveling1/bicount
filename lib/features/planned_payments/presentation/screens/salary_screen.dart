import 'package:bicount/features/recurring_fundings/presentation/screens/planned_payments_screen.dart';
import 'package:flutter/material.dart';

class SalaryScreen extends StatelessWidget {
  const SalaryScreen({
    super.key,
    this.focusRecurringFundingId,
    this.focusExpectedDate,
  });

  final String? focusRecurringFundingId;
  final String? focusExpectedDate;

  @override
  Widget build(BuildContext context) {
    return PlannedPaymentsScreen(
      focusRecurringFundingId: focusRecurringFundingId,
      focusExpectedDate: focusExpectedDate,
    );
  }
}

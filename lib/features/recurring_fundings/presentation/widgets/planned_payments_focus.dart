import 'package:bicount/features/planned_payments/domain/entities/transaction_dashboard_entity.dart';
import 'package:bicount/features/planned_payments/domain/entities/transaction_occurrence_entity.dart';

/// Picks the occurrence a notification or widget link points at, looking in
/// both salaries and planned expenses. Falls back to the first one listed.
TransactionOccurrenceEntity? resolveFocusedOccurrence({
  required TransactionDashboardEntity salary,
  required TransactionDashboardEntity expense,
  required String recurringFundingId,
  required String expectedDate,
}) {
  final occurrences = [
    ...salary.attentionOccurrences,
    ...salary.recentReceivedOccurrences,
    ...expense.attentionOccurrences,
    ...expense.recentReceivedOccurrences,
  ];
  if (occurrences.isEmpty) {
    return null;
  }

  return occurrences.firstWhere(
    (occurrence) =>
        occurrence.recurringTransfert.recurringTransfertId ==
            recurringFundingId &&
        occurrence.expectedDate.toIso8601String().startsWith(expectedDate),
    orElse: () => occurrences.first,
  );
}

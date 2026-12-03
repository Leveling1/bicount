import 'package:bicount/features/planned_payments/domain/entities/transaction_occurrence_entity.dart';

abstract class SalaryLocalDataSource {
  Future<void> confirmSalaryOccurrence(TransactionOccurrenceEntity occurrence);
  Future<void> continueSalaryAutomatically(
    TransactionOccurrenceEntity occurrence,
  );
}

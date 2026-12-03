import 'package:bicount/core/errors/failure.dart';
import 'package:bicount/features/planned_payments/data/data_sources/local_datasource/salary_local_datasource.dart';
import 'package:bicount/features/planned_payments/domain/entities/transaction_occurrence_entity.dart';
import 'package:bicount/features/planned_payments/domain/repositories/salary_repository.dart';

class SalaryRepositoryImpl implements SalaryRepository {
  SalaryRepositoryImpl({required this.localDataSource});

  final SalaryLocalDataSource localDataSource;

  @override
  Future<void> confirmSalaryOccurrence(
    TransactionOccurrenceEntity occurrence,
  ) async {
    try {
      await localDataSource.confirmSalaryOccurrence(occurrence);
    } catch (_) {
      throw MessageFailure(
        message: 'Unable to confirm this salary payment right now.',
      );
    }
  }

  @override
  Future<void> continueSalaryAutomatically(
    TransactionOccurrenceEntity occurrence,
  ) async {
    try {
      await localDataSource.continueSalaryAutomatically(occurrence);
    } catch (_) {
      throw MessageFailure(
        message: 'Unable to update this salary tracking right now.',
      );
    }
  }
}

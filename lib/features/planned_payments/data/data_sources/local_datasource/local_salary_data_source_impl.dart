import 'package:bicount/core/services/offline_finance_local_service.dart';
import 'package:bicount/features/currency/data/repositories/currency_repository_impl.dart';
import 'package:bicount/features/recurring_fundings/data/data_sources/local_datasource/local_recurring_transfert_data_source_impl.dart';
import 'package:bicount/features/planned_payments/data/data_sources/local_datasource/salary_local_datasource.dart';
import 'package:bicount/features/planned_payments/domain/entities/transaction_occurrence_entity.dart';

class LocalSalaryDataSourceImpl implements SalaryLocalDataSource {
  LocalSalaryDataSourceImpl({
    required CurrencyRepositoryImpl currencyRepository,
    OfflineFinanceLocalService? offlineFinanceLocalService,
  }) : _delegate = LocalRecurringTransfertDataSourceImpl(
         currencyRepository: currencyRepository,
         offlineFinanceLocalService: offlineFinanceLocalService,
       );

  final LocalRecurringTransfertDataSourceImpl _delegate;

  @override
  Future<void> confirmSalaryOccurrence(
    TransactionOccurrenceEntity occurrence,
  ) async {
    await _delegate.confirmSalaryOccurrence(
      occurrence,
      confirmedAmount: occurrence.amount,
      confirmedCurrency: occurrence.currency,
    );
  }

  @override
  Future<void> continueSalaryAutomatically(
    TransactionOccurrenceEntity occurrence,
  ) async {
    await _delegate.confirmSalaryOccurrence(
      occurrence,
      confirmedAmount: occurrence.amount,
      confirmedCurrency: occurrence.currency,
      switchToAutomatic: true,
    );
  }
}

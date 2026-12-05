import 'package:bicount/features/recurring_fundings/data/models/recurring_transfert.model.dart';
import 'package:bicount/features/recurring_fundings/domain/entities/recurring_plan_pause_action.dart';
import 'package:bicount/features/recurring_fundings/domain/entities/update_recurring_transfert_request_entity.dart';
import 'package:bicount/features/planned_payments/domain/entities/transaction_occurrence_entity.dart';

abstract class RecurringTransfertLocalDataSource {
  Future<void> updateRecurringTransfert(
    UpdateRecurringTransfertRequestEntity request,
  );
  Future<void> terminateRecurringTransfert(
    RecurringTransfertModel recurringTransfert,
  );
  Future<void> changePauses({
    required String ownerUid,
    required RecurringPlanPauseAction action,
    required List<RecurringPlanPauseChange> changes,
  });
  Future<void> deleteRecurringTransfert(
    RecurringTransfertModel recurringTransfert,
  );
  Future<void> confirmSalaryOccurrence(
    TransactionOccurrenceEntity occurrence, {
    required double confirmedAmount,
    required String confirmedCurrency,
    String? walletId,
    DateTime? receivedDate,
    bool switchToAutomatic = false,
  });
}

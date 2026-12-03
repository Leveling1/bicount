import 'package:bicount/features/planned_payments/domain/entities/transaction_occurrence_entity.dart';
import 'package:bicount/features/planned_payments/domain/entities/transaction_plan_summary_entity.dart';
import 'package:equatable/equatable.dart';

class TransactionDashboardEntity extends Equatable {
  const TransactionDashboardEntity({
    required this.plans,
    required this.attentionOccurrences,
    required this.recentReceivedOccurrences,
    required this.dueTodayAmount,
    required this.overdueAmount,
    required this.dueTodayCount,
    required this.overdueCount,
    required this.nextExpectedDate,
  });

  final List<TransactionPlanSummaryEntity> plans;
  final List<TransactionOccurrenceEntity> attentionOccurrences;
  final List<TransactionOccurrenceEntity> recentReceivedOccurrences;
  final double dueTodayAmount;
  final double overdueAmount;
  final int dueTodayCount;
  final int overdueCount;
  final DateTime? nextExpectedDate;

  bool get hasPlans => plans.isNotEmpty;
  bool get hasAttention => attentionOccurrences.isNotEmpty;
  double get totalOutstandingAmount => dueTodayAmount + overdueAmount;

  @override
  List<Object?> get props => [
    plans,
    attentionOccurrences,
    recentReceivedOccurrences,
    dueTodayAmount,
    overdueAmount,
    dueTodayCount,
    overdueCount,
    nextExpectedDate,
  ];
}

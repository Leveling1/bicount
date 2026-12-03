import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:bicount/core/localization/runtime_message_localizer.dart';
import 'package:bicount/core/services/notification_helper.dart';
import 'package:bicount/core/services/open_occurrence_sheet.dart';
import 'package:bicount/core/widgets/custom_app_bar.dart';
import 'package:bicount/features/currency/presentation/bloc/currency_cubit.dart';
import 'package:bicount/features/main/presentation/bloc/main_bloc.dart';
import 'package:bicount/features/recurring_fundings/presentation/bloc/recurring_transfert_bloc.dart';
import 'package:bicount/features/recurring_fundings/presentation/bloc/recurring_transfert_state.dart';
import 'package:bicount/features/recurring_fundings/presentation/widgets/planned_payments_body.dart';
import 'package:bicount/features/recurring_fundings/presentation/widgets/planned_payments_error_state.dart';
import 'package:bicount/features/recurring_fundings/presentation/widgets/planned_payments_focus.dart';
import 'package:bicount/features/transaction/presentation/widgets/segment_control.dart';
import 'package:bicount/features/planned_payments/domain/entities/transaction_dashboard_entity.dart';
import 'package:bicount/features/planned_payments/presentation/widgets/transaction_screen_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class PlannedPaymentsScreen extends StatefulWidget {
  const PlannedPaymentsScreen({
    super.key,
    this.focusRecurringFundingId,
    this.focusExpectedDate,
  });

  final String? focusRecurringFundingId;
  final String? focusExpectedDate;

  @override
  State<PlannedPaymentsScreen> createState() => _PlannedPaymentsScreenState();
}

class _PlannedPaymentsScreenState extends State<PlannedPaymentsScreen> {
  final SegmentedControlController _kind = SegmentedControlController();
  bool _hasOpenedFocusedOccurrence = false;

  @override
  void dispose() {
    _kind.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currencyConfig = context.watch<CurrencyCubit>().state.config;

    return BlocConsumer<RecurringTransfertBloc, RecurringTransfertState>(
      listener: _onStateChanged,
      builder: (context, recurringState) {
        return BlocBuilder<MainBloc, MainState>(
          builder: (context, state) {
            return Scaffold(
              appBar: CustomAppBar(
                title: context.l10n.salaryTrackingTitle,
                leading: _buildBackButton(context),
                automaticallyImplyLeading: false,
              ),
              body: switch (state) {
                MainLoaded() => PlannedPaymentsBody(
                  state: state,
                  currencyConfig: currencyConfig,
                  kind: _kind,
                  onDashboardsBuilt: (salary, expense) =>
                      _openFocusedOccurrenceIfNeeded(context, salary, expense),
                ),
                MainError() => PlannedPaymentsErrorState(
                  onRetry: () =>
                      context.read<MainBloc>().add(GetAllStartData()),
                ),
                _ => const TransactionScreenSkeleton(),
              },
            );
          },
        );
      },
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return BackButton(
      onPressed: () {
        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
          return;
        }
        context.go('/');
      },
    );
  }

  void _openFocusedOccurrenceIfNeeded(
    BuildContext context,
    TransactionDashboardEntity salary,
    TransactionDashboardEntity expense,
  ) {
    if (_hasOpenedFocusedOccurrence) {
      return;
    }

    final recurringFundingId = widget.focusRecurringFundingId;
    final expectedDate = widget.focusExpectedDate;
    if (recurringFundingId == null ||
        recurringFundingId.isEmpty ||
        expectedDate == null ||
        expectedDate.isEmpty) {
      return;
    }

    final target = resolveFocusedOccurrence(
      salary: salary,
      expense: expense,
      recurringFundingId: recurringFundingId,
      expectedDate: expectedDate,
    );
    if (target == null) {
      return;
    }

    _hasOpenedFocusedOccurrence = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _kind.setSelectedIndex(target.isExpense ? 1 : 0);
      openOccurrenceSheet(context, target);
    });
  }

  void _onStateChanged(BuildContext context, RecurringTransfertState state) {
    if (state is RecurringTransfertActionSuccess) {
      final message = switch (state.message) {
        'Recurring salary confirmed.' =>
          context.l10n.salaryPaymentConfirmedSuccess,
        'Recurring salary switched to automatic mode.' =>
          context.l10n.salaryAutomaticModeEnabledSuccess,
        _ => state.message,
      };
      NotificationHelper.showSuccessNotification(context, message);
      return;
    }

    if (state is RecurringTransfertActionFailure) {
      NotificationHelper.showFailureNotification(
        context,
        localizeRuntimeMessage(context, state.message),
      );
    }
  }
}

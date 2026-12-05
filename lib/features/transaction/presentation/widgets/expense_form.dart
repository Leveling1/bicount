import 'package:bicount/core/widgets/wallet_corner_theme.dart';
import 'package:bicount/core/constants/backend_environment.dart';
import 'package:bicount/features/wallet/presentation/widgets/wallet_picker.dart';
import 'package:bicount/core/constants/constants.dart';
import 'package:bicount/core/constants/friend_const.dart';
import 'package:bicount/core/constants/state_app.dart';
import 'package:bicount/core/constants/subscription_const.dart';
import 'package:bicount/core/constants/transaction_types.dart';
import 'package:bicount/core/errors/failure.dart';
import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:bicount/core/localization/runtime_message_localizer.dart';
import 'package:bicount/core/services/notification_helper.dart';
import 'package:bicount/core/services/smooth_insert.dart';
import 'package:bicount/core/utils/form_date_utils.dart';
import 'package:bicount/core/widgets/custom_amount_field.dart';
import 'package:bicount/core/widgets/custom_button.dart';
import 'package:bicount/core/widgets/custom_form_text_field.dart';
import 'package:bicount/features/authentification/data/models/user.model.dart';
import 'package:bicount/features/main/data/models/friends.model.dart';
import 'package:bicount/features/transaction/domain/entities/create_transaction_request_entity.dart';
import 'package:bicount/features/recurring_fundings/data/models/recurring_transfert.model.dart';
import 'package:bicount/features/transaction/domain/entities/transaction_entity.dart';
import 'package:bicount/features/transaction/domain/services/recurring_edit_prefill.dart';
import 'package:bicount/features/transaction/domain/services/transaction_split_resolver.dart';
import 'package:bicount/features/transaction/presentation/widgets/split_preview_result.dart';
import 'package:bicount/features/transaction/presentation/widgets/transfer_form_beneficiaries_section.dart';
import 'package:bicount/features/transaction/presentation/widgets/transfer_form_beneficiary_list.dart';
import 'package:bicount/features/transaction/presentation/widgets/transfer_form_debt_section.dart';
import 'package:bicount/features/transaction/presentation/widgets/transfer_form_execution_section.dart';
import 'package:bicount/features/transaction/presentation/widgets/transfer_form_recurring_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/themes/app_dimens.dart';
import '../bloc/transaction_bloc.dart';
import 'transaction_form_helpers.dart';

part 'expense/expense_form_execution.dart';
part 'expense/expense_form_helpers.dart';
part 'expense/expense_form_interactions.dart';
part 'expense/expense_form_prefill.dart';
part 'expense/expense_form_sections.dart';
part 'expense/expense_form_split_logic.dart';
part 'expense/expense_form_submission.dart';

class ExpenseForm extends StatefulWidget {
  const ExpenseForm({
    super.key,
    required this.user,
    required this.friends,
    this.initialTransaction,
    this.linkedPlan,
    this.prefilledFriend,
    this.prefilledWalletId,
    this.onCompleted,
  });

  final UserModel? user;
  final List<FriendsModel> friends;
  final TransactionEntity? initialTransaction;

  /// Plan [initialTransaction] is an occurrence of, shown read-only.
  final RecurringTransfertModel? linkedPlan;
  final FriendsModel? prefilledFriend;
  final String? prefilledWalletId;
  final VoidCallback? onCompleted;

  @override
  State<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<ExpenseForm>
    with TransactionFormHelpers<ExpenseForm> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _date = TextEditingController();
  final TextEditingController _amount = TextEditingController();
  String? _walletId;
  final TextEditingController _currency = TextEditingController();
  final TextEditingController _beneficiary = TextEditingController();
  final TextEditingController _debtDueDate = TextEditingController();
  final TextEditingController _debtExpectedRepaymentAmount =
      TextEditingController();
  final TextEditingController _debtExpectedRepaymentCurrency =
      TextEditingController();
  final TextEditingController _sender = TextEditingController();
  final TextEditingController _note = TextEditingController();

  final List<FriendsModel> _beneficiaryList = [];
  final Map<String, TextEditingController> _splitControllers = {};
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TransactionSplitResolver _splitResolver =
      const TransactionSplitResolver();

  TransactionSplitMode _splitMode = TransactionSplitMode.equal;
  bool _didPrefillInitialTransaction = false;
  bool _isDebt = false;
  bool _isRecurring = false;
  bool canEditAllFields = true;
  int _recurringFrequency = Frequency.monthly;
  int _recurringTypeId = TransactionTypes.subscriptionCode;
  int _recurringExecutionMode = AppExecutionMode.backendAutomatic;
  bool _recurringReminderEnabled = true;

  @override
  UserModel? get transactionFormUser => widget.user;

  @override
  int get transactionFormType => TransactionTypes.expenseCode;

  @override
  int get transactionFormPartyType => _isDebt
      ? TransactionTypes.debtCode
      : _isRecurring
      ? _recurringTypeId
      : transactionFormType;

  @override
  List<FriendsModel> get transactionFormFriends => widget.friends;

  @override
  TextEditingController get transactionDateController => _date;

  @override
  TextEditingController get transactionCurrencyController => _currency;

  @override
  Map<String, TextEditingController> get transactionSplitControllers =>
      _splitControllers;

  @override
  void initState() {
    super.initState();
    if (widget.initialTransaction == null) {
      _walletId = widget.prefilledWalletId;
    }
    _date.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
    _amount.addListener(_onRealtimePreviewDependencyChanged);
    _currency.addListener(_onRealtimePreviewDependencyChanged);

    if (widget.prefilledFriend != null && widget.initialTransaction == null) {
      _beneficiaryList.add(widget.prefilledFriend!);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _prefillInitialTransactionIfNeeded();
  }

  @override
  void dispose() {
    _amount.removeListener(_onRealtimePreviewDependencyChanged);
    _currency.removeListener(_onRealtimePreviewDependencyChanged);
    _name.dispose();
    _date.dispose();
    _amount.dispose();
    _currency.dispose();
    _beneficiary.dispose();
    _debtDueDate.dispose();
    _debtExpectedRepaymentAmount.dispose();
    _sender.dispose();
    _note.dispose();
    for (final controller in _splitControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _buildForm(context);

  void _update(VoidCallback callback) {
    if (!mounted) return;

    // Vérifie si on est en phase build
    if (SchedulerBinding.instance.schedulerPhase != SchedulerPhase.idle) {
      // Délaye après build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(callback);
      });
      return;
    }

    setState(callback);
  }

  void _onRealtimePreviewDependencyChanged() {
    if (!mounted) {
      return;
    }
    _update(() {});
  }
}

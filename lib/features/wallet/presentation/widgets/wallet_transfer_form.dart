import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:bicount/core/themes/app_dimens.dart';
import 'package:bicount/core/widgets/custom_button.dart';
import 'package:bicount/core/widgets/custom_form_text_field.dart';
import 'package:bicount/core/widgets/wallet/wallet_presentation.dart';
import 'package:bicount/features/currency/presentation/bloc/currency_cubit.dart';
import 'package:bicount/features/transaction/domain/entities/transaction_entity.dart';
import 'package:bicount/features/wallet/data/models/wallet_model.dart';
import 'package:bicount/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:bicount/features/wallet/presentation/widgets/wallet_picker.dart';
import 'package:bicount/features/wallet/presentation/widgets/wallet_transfer_amount_field.dart';
import 'package:bicount/features/wallet/presentation/widgets/wallet_transfer_form_helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class WalletTransferForm extends StatefulWidget {
  const WalletTransferForm({
    super.key,
    required this.wallets,
    required this.repository,
    this.initialTransfer,
  });

  final List<WalletModel> wallets;
  final WalletRepository repository;

  /// When set, the form edits this internal transfer instead of creating one.
  final TransactionEntity? initialTransfer;

  @override
  State<WalletTransferForm> createState() => _WalletTransferFormState();
}

class _WalletTransferFormState extends State<WalletTransferForm> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  late String _source = widget.wallets.first.id;
  late String _target = widget.wallets[1].id;
  final _currency = TextEditingController();
  final _title = TextEditingController();
  final _date = TextEditingController(
    text: DateFormat('dd/MM/yyyy').format(DateTime.now()),
  );
  bool _saving = false;
  bool _didPrefill = false;

  bool get _isEditing => widget.initialTransfer != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialTransfer;
    if (initial == null) return;
    final wallets = widget.wallets;
    _source =
        initialTransferWalletId(wallets, initial.senderWalletId) ?? _source;
    _target =
        initialTransferWalletId(wallets, initial.beneficiaryWalletId) ??
        _target;
    _amount.text = formatTransferAmount(initial.amount);
    _currency.text = initial.currency;
    _date.text = DateFormat('dd/MM/yyyy').format(initial.date);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final initial = widget.initialTransfer;
    if (_didPrefill || initial == null) return;
    _didPrefill = true;
    // A title that is only the generated default keeps following the wallets.
    if (initial.name != _defaultTitle(context)) _title.text = initial.name;
  }

  DateTime _resolveDate() =>
      resolveTransferDate(_date.text, widget.initialTransfer?.date);

  double? get _value =>
      double.tryParse(_amount.text.trim().replaceAll(',', '.'));

  WalletModel _wallet(String id) =>
      widget.wallets.firstWhere((wallet) => wallet.id == id);

  String _defaultTitle(BuildContext context) =>
      context.l10n.walletTransferTitle(
        walletLabel(context, _wallet(_source)),
        walletLabel(context, _wallet(_target)),
      );

  @override
  void dispose() {
    _title.dispose();
    _date.dispose();
    _amount.dispose();
    _currency.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || _form.currentState?.validate() != true) return;
    if (_source == _target) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.walletDifferent)));
      return;
    }
    final currency = _currency.text.isEmpty
        ? context.read<CurrencyCubit>().state.config.referenceCurrencyCode
        : _currency.text;
    setState(() => _saving = true);
    try {
      final title = _title.text.trim().isEmpty
          ? _defaultTitle(context)
          : _title.text.trim();
      await submitWalletTransfer(
        widget.repository,
        initial: widget.initialTransfer,
        from: _wallet(_source),
        to: _wallet(_target),
        amount: _value!,
        currency: currency,
        title: title,
        date: _resolveDate(),
      );
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.walletError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimens.spacingMedium,
        children: [
          Text(
            _isEditing ? l10n.transactionEditTitle : l10n.walletTransfer,
            style: theme.textTheme.headlineLarge,
            textAlign: TextAlign.center,
          ),
          WalletDropdown(
            label: l10n.walletFrom,
            useSharedMenu: true,
            wallets: widget.wallets,
            value: _source,
            onChanged: (id) => setState(() => _source = id),
          ),
          WalletDropdown(
            label: l10n.walletTo,
            useSharedMenu: true,
            wallets: widget.wallets,
            value: _target,
            onChanged: (id) => setState(() => _target = id),
          ),
          WalletTransferAmountField(
            amount: _amount,
            currency: _currency,
            valueOf: () => _value,
          ),
          CustomFormField(
            controller: _date,
            label: l10n.commonWhen,
            hint: l10n.commonDateHint,
            inputType: TextInputType.datetime,
            isDate: true,
          ),
          CustomFormField(
            controller: _title,
            label: l10n.commonTitle,
            hint: _defaultTitle(context),
            enableValidator: false,
          ),
          CustomButton(
            text: l10n.commonSave,
            loading: _saving,
            onPressed: _save,
          ),
          AppDimens.spacerSmall,
        ],
      ),
    );
  }
}

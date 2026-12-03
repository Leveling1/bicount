part of '../expense_form.dart';

extension _ExpenseFormInteractions on _ExpenseFormState {
  // ignore: unused_element
  void onCurrentUserChanged(bool? checked) {
    _update(() {
      if (checked == true) {
        _sender.text = context.l10n.commonMe;
      } else {
        _sender.clear();
      }
    });
  }

  void _onSplitModeChanged(TransactionSplitMode mode) {
    _update(() {
      _splitMode = mode;
      if (mode != TransactionSplitMode.equal) {
        _seedSplitInputsForCurrentMode(overwrite: false);
      }
    });
  }

  // ignore: unused_element
  void _resetSplitInputs() {
    _update(() {
      _seedSplitInputsForCurrentMode(overwrite: true);
    });
  }

  void _onSplitValueChanged(String _) {
    _update(() {});
  }

  void _addBeneficiary() {
    final rawValue = _beneficiary.text.trim();
    if (rawValue.isEmpty) {
      return;
    }

    if (_isDebt && _beneficiaryList.isNotEmpty) {
      NotificationHelper.showFailureNotification(
        context,
        context.l10n.transactionDebtSingleBeneficiaryOnly,
      );
      return;
    }

    if (_isEditing && _beneficiaryList.isNotEmpty) {
      NotificationHelper.showFailureNotification(
        context,
        context.l10n.transactionEditSingleBeneficiaryOnly,
      );
      return;
    }

    final beneficiary = resolveParty(rawValue);
    final resolvedBeneficiaryKey = beneficiaryKey(beneficiary);
    final exists = _beneficiaryList.any(
      (friend) => beneficiaryKey(friend) == resolvedBeneficiaryKey,
    );
    if (exists) {
      NotificationHelper.showFailureNotification(
        context,
        context.l10n.transactionDuplicateBeneficiary,
      );
      return;
    }

    _update(() {
      _beneficiaryList.add(beneficiary);
      _beneficiary.clear();
      splitControllerFor(beneficiary);
      if (_splitMode != TransactionSplitMode.equal) {
        _seedSplitInputsForCurrentMode(overwrite: false);
      }
    });
  }

  void _removeBeneficiary(int index) {
    _update(() {
      final removed = _beneficiaryList.removeAt(index);
      final key = beneficiaryKey(removed);
      _splitControllers.remove(key)?.dispose();
    });
  }

  void clearForm() {
    _update(() {
      _name.clear();
      _date.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
      _amount.clear();
      _currency.clear();
      _beneficiary.clear();
      _sender.clear();
      _note.clear();
      _debtDueDate.clear();
      _debtExpectedRepaymentAmount.clear();
      _beneficiaryList.clear();
      _splitMode = TransactionSplitMode.equal;
      _isDebt = false;
      _isRecurring = false;
      _recurringFrequency = Frequency.monthly;
      _recurringTypeId = TransactionTypes.subscriptionCode;
      _recurringExecutionMode = AppExecutionMode.manualConfirmation;
      _recurringReminderEnabled = true;
      for (final controller in _splitControllers.values) {
        controller.dispose();
      }
      _splitControllers.clear();
    });
  }
}

import 'package:bicount/features/transaction/domain/entities/transaction_entity.dart';
import 'package:bicount/features/wallet/data/models/wallet_model.dart';
import 'package:bicount/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:bicount/features/wallet/presentation/widgets/wallet_transfer_form.dart';
import 'package:flutter/material.dart';

/// Edits an internal transfer from its detail sheet.
class WalletTransferEdit extends StatefulWidget {
  const WalletTransferEdit({super.key, required this.transfer});

  final TransactionEntity transfer;

  @override
  State<WalletTransferEdit> createState() => _WalletTransferEditState();
}

class _WalletTransferEditState extends State<WalletTransferEdit> {
  late final _repository = WalletRepositoryImpl();
  late final _wallets = _repository.watch();

  @override
  Widget build(BuildContext context) {
    final transfer = widget.transfer;
    return StreamBuilder<List<WalletModel>>(
      stream: _wallets,
      builder: (context, snapshot) {
        // An archived wallet stays selectable only when the transfer uses it.
        final wallets = (snapshot.data ?? const <WalletModel>[])
            .where(
              (wallet) =>
                  wallet.archivedAt == null ||
                  wallet.id == transfer.senderWalletId ||
                  wallet.id == transfer.beneficiaryWalletId,
            )
            .toList();
        if (wallets.length < 2) return const SizedBox.shrink();
        return WalletTransferForm(
          wallets: wallets,
          repository: _repository,
          initialTransfer: transfer,
        );
      },
    );
  }
}

import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:bicount/core/utils/confirm_delete.dart';
import 'package:bicount/core/widgets/app_popup_menu_item.dart';
import 'package:bicount/features/wallet/data/models/wallet_model.dart';
import 'package:bicount/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:flutter/material.dart';

/// Opens the small menu offered by a long press on a wallet card.
Future<bool> showWalletDeleteMenu(
  BuildContext context,
  Offset globalPosition,
) async {
  final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
  final selected = await showMenu<bool>(
    context: context,
    position: RelativeRect.fromRect(
      globalPosition & Size.zero,
      Offset.zero & overlay.size,
    ),
    items: [
      AppPopupMenuItem<bool>(
        value: true,
        child: Text(context.l10n.walletDelete),
      ),
    ],
  );
  return selected == true;
}

/// Asks for confirmation, deletes the wallet and reports a failure.
Future<void> confirmWalletDelete(
  BuildContext context,
  WalletRepository repository,
  WalletModel wallet,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  await confirmDelete(
    context,
    title: l10n.walletDeleteTitle,
    description: l10n.walletDeleteMessage,
    cta: l10n.walletDelete,
    onConfirm: () async {
      try {
        await repository.delete(wallet);
      } catch (_) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.walletDeleteError)),
        );
      }
    },
  );
}

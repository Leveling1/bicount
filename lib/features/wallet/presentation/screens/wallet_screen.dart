import 'package:bicount/core/animations/bicount_pressable.dart';
import 'package:bicount/core/localization/l10n_extensions.dart';
import 'package:bicount/core/themes/app_dimens.dart';
import 'package:bicount/core/widgets/custom_bottom_sheet.dart';
import 'package:bicount/core/widgets/custom_button.dart';
import 'package:bicount/features/wallet/data/models/wallet_model.dart';
import 'package:bicount/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:bicount/features/wallet/presentation/widgets/wallet_delete_menu.dart';
import 'package:bicount/features/wallet/presentation/widgets/wallet_editor.dart';
import 'package:bicount/features/wallet/presentation/widgets/wallet_overview_card.dart';
import 'package:bicount/features/wallet/presentation/widgets/wallet_transfer_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key, required this.onOpenTransactions});

  final ValueChanged<String> onOpenTransactions;

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  Future<void> _showEditor([WalletModel? wallet]) =>
      showCustomBottomSheet<void>(
        context: context,
        minHeight: 0.95,
        scrollEnabled: false,
        horizontalPadding: 0,
        child: WalletEditor(wallet: wallet),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: false,
        titleSpacing: AppSizes.dp28,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(l10n.walletTitle, style: theme.textTheme.titleMedium),
        actions: [
          BlocBuilder<WalletBloc, WalletState>(
            builder: (context, state) {
              final active = state.wallets
                  .where((wallet) => wallet.archivedAt == null)
                  .toList();
              final hasMultiple = active.length >= 2;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasMultiple)
                    CustomIconButton(
                      icon: Icons.swap_horiz,
                      tooltip: l10n.walletTransfer,
                      onPressed: () => showCustomBottomSheet<void>(
                        context: context,
                        minHeight: 0.95,
                        child: WalletTransferForm(
                          wallets: active,
                          repository: context.read<WalletBloc>().repository,
                        ),
                      ),
                    ),
                  if (hasMultiple)
                    CustomIconButton(
                      icon: Icons.add,
                      tooltip: l10n.walletNew,
                      onPressed: () => _showEditor(),
                    )
                  else
                    BicountPressable.button(
                      builder: (statesController) => FilledButton(
                        statesController: statesController,
                        style: FilledButton.styleFrom(
                          backgroundColor: theme.colorScheme.onSurface,
                          foregroundColor: theme.colorScheme.surface,
                          minimumSize: const Size(0, AppSizes.dp36),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimens.paddingSmallMedium,
                          ),
                          textStyle: theme.textTheme.labelMedium,
                        ),
                        onPressed: () => _showEditor(),
                        child: Text(l10n.walletNew),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(width: AppDimens.paddingMedium),
        ],
      ),
      body: BlocBuilder<WalletBloc, WalletState>(
        builder: (context, state) {
          final wallets = state.wallets;
          final active = wallets
              .where((wallet) => wallet.archivedAt == null)
              .toList();
          final balances = state.balances ?? const [];
          return ListView(
            padding: AppDimens.appPadding,
            children: [
              for (final wallet in [
                ...active,
                ...wallets.where((wallet) => wallet.archivedAt != null),
              ])
                Padding(
                  key: ValueKey(wallet.id),
                  padding: const EdgeInsets.only(
                    bottom: AppDimens.paddingMedium,
                  ),
                  child: WalletOverviewCard(
                    wallet: wallet,
                    balances: balances
                        .where((row) => row.walletId == wallet.id)
                        .toList(),
                    onEdit: wallet.isDefault && wallet.createdAt.isEmpty
                        ? null
                        : () => _showEditor(wallet),
                    onTransactions: () => widget.onOpenTransactions(wallet.id),
                    onDelete: wallet.isDefault
                        ? null
                        : () => confirmWalletDelete(
                            context,
                            context.read<WalletBloc>().repository,
                            wallet,
                          ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

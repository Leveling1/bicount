part of 'main_screen.dart';

extension _MainScreenLayout on _MainScreenState {
  Widget _buildShell(BuildContext context) {
    _scheduleInvitePresentation(GoRouterState.of(context).uri);
    final titles = localizedMainShellTitles(context);
    final currentUri = GoRouterState.of(context).uri;
    final currencyConfig = context.watch<CurrencyCubit>().state.config;
    // Registers this screen as a Theme dependent. Without it a brightness
    // change rebuilds the themed descendants but not this build method, so
    // the home widget keeps syncing the previous light/dark palette until
    // the app is restarted.
    final brightness = Theme.of(context).brightness;

    return BlocConsumer<MainBloc, MainState>(
      listener: _onStateChanged,
      builder: (context, state) {
        final data = state is MainLoaded
            ? state.startData
            : MainEntity.fromEmpty();
        final preparedData = prepareMainScreenData(data);

        _scheduleHomeWidgetSync(
          context,
          state: state,
          data: preparedData,
          currencyConfig: currencyConfig,
          brightness: brightness,
        );
        _maybeHandlePendingWidgetAction(
          currentUri,
          state: state,
          data: preparedData,
        );

        const hasSharedContainer = BackendEnvironment.walletsEnabled;
        final enableWalletSwipe =
            hasSharedContainer && _selectedIndex == 0 && state is MainLoaded;
        final shell = HomeWalletTransition(
          enabled: enableWalletSwipe,
          hasSharedContainer: hasSharedContainer,
          selectedIndex: _selectedIndex,
          onSelectTab: _onItemTapped,
          onSelectCoveredTab: (index) => _onItemTapped(index, animate: false),
          onOpenWalletTransactions: (walletId) {
            FocusScope.of(context).unfocus();
            searchTransaction.clear();
            _updateShell(() {
              _transactionWalletId = walletId;
              _selectedIndexTransaction = 0;
              showSearchBar = false;
            });
          },
          builder: (openWallets) => Scaffold(
            backgroundColor: hasSharedContainer
                ? Theme.of(context).scaffoldBackgroundColor
                : Theme.of(context).bottomNavigationBarTheme.backgroundColor,
            appBar: MainShellAppBar(
              connectionState: preparedData.connectionState,
              title: titles[_selectedIndex],
              selectedIndex: _selectedIndex,
              showSearchBar: showSearchBar,
              onToggleSearch: _toggleSearch,
              onAddFunds: _openAddFundsSheet,
              onOpenSettings: () => context.push('/settings'),
              debts: preparedData.debts,
              recurringTransferts: preparedData.recurringTransferts,
            ),
            body: MainShellBody(
              selectedIndex: _selectedIndex,
              showSearchBar: showSearchBar,
              searchController: searchTransaction,
              pageController: pageController,
              lockHorizontalPaging: enableWalletSwipe,
              hasSharedContainer: hasSharedContainer,
              onPageChanged: _onPageChanged,
              screens: state is MainLoaded
                  ? _buildScreens(preparedData, openWallets)
                  : List.generate(
                      4,
                      (index) => MainLoadingSkeleton(index: index),
                    ),
            ),
            bottomNavigationBar: hasSharedContainer
                ? null
                : CustomBottomNavigationBar(
                    selectedIndex: _selectedIndex,
                    onTap: _onItemTapped,
                  ),
            floatingActionButton: Builder(
              builder: (context) => MainShellFab(
                selectedIndex: _selectedIndex,
                onPressed: () => openTransactionSheet(
                  context,
                  preparedData,
                  prefilledExpenseWalletId: BackendEnvironment.walletsEnabled
                      ? context
                            .read<WalletBloc>()
                            .state
                            .resolveTransactionWalletId(
                              preparedData.user.uid,
                              _transactionWalletId,
                            )
                      : null,
                ),
                transaction: preparedData.transactions.length,
              ),
            ),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerFloat,
          ),
        );
        final shellWithWhatsNew = WhatsNewPrompt(
          enabled:
              state is MainLoaded &&
              preparedData.user.uid.isNotEmpty &&
              _selectedIndex == 0 &&
              currentUri.path == '/' &&
              !currentUri.hasQuery &&
              BicountHomeWidgetService.instance.pendingAction == null,
          child: shell,
        );
        if (!BackendEnvironment.walletsEnabled) return shellWithWhatsNew;
        return BlocProvider(
          create: (context) => WalletBloc(
            WalletRepositoryImpl(
              deleteDebtLinked: (transaction) => context
                  .read<DebtRepositoryImpl>()
                  .deleteDebtLinkedTransaction(
                    TransactionEntity.fromTransaction(transaction),
                  ),
            ),
            balanceChanges: context.read<MainBloc>().stream.where(
              (state) => state is MainLoaded,
            ),
            currencyConfig: context.read<CurrencyCubit>().state.config,
            currencyChanges: context.read<CurrencyCubit>().stream.map(
              (state) => state.config,
            ),
          )..add(const WatchWallets()),
          child: shellWithWhatsNew,
        );
      },
    );
  }

  List<Widget> _buildScreens(MainEntity data, VoidCallback openWallets) {
    final currentUri = GoRouterState.of(context).uri;
    final focusTransactionId = currentUri.path == '/transaction'
        ? currentUri.queryParameters['tid']
        : null;
    return [
      HomeScreen(onCardTap: _goToPage, data: data, onOpenWallets: openWallets),
      const AnalysisScreen(),
      TransactionScreen(
        data: data,
        showSearchBar: showSearchBar,
        searchController: searchTransaction,
        selectedIndexTransaction: _selectedIndexTransaction,
        onTransactionFilterTap: _onItemTappedTransaction,
        walletId: _transactionWalletId,
        onWalletChanged: (id) => _updateShell(() => _transactionWalletId = id),
        focusTransactionId: focusTransactionId,
      ),
      ProfileScreen(data: data),
    ];
  }
}

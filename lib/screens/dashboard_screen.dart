import 'package:expense_tracker/constants/app_typography.dart';
import 'package:expense_tracker/providers/app_state.dart';
import 'package:expense_tracker/screens/record_transaction_screen.dart';
import 'package:expense_tracker/services/supabase_service.dart';
import 'package:expense_tracker/utils/formatters.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/color.dart';
import 'add_business_screen.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import '../widgets/custom_header.dart';
import '../widgets/custome_graph.dart';
import '../widgets/dashboard_drawer.dart';
import '../widgets/skeleton_loading.dart';
import '../widgets/transaction_card.dart';
import 'all_transactions_screen.dart';
import 'business_settings_screen.dart';
import 'parties_screen.dart';
import 'projects_screen.dart';
import 'wallets_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _currentIndex = 0;
  bool _isPageAnimating = false;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openRecordTransaction(String type) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecordTransactionScreen(initialTransactionType: type),
      ),
    );
  }

  void _openBusinessSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BusinessSettingsScreen()),
    );
  }

  void _openAddBusiness() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddBusinessScreen()),
    );
  }

  void _openAllTransactions() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AllTransactionsScreen()),
    );
  }

  Future<void> _onNavTap(int index) async {
    if (index == _currentIndex) return;
    final previousIndex = _currentIndex;
    setState(() => _currentIndex = index);

    if (!_pageController.hasClients) return;

    _isPageAnimating = true;
    try {
      if ((index - previousIndex).abs() > 1) {
        _pageController.jumpToPage(
          index > previousIndex ? index - 1 : index + 1,
        );
      }
      await _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } finally {
      _isPageAnimating = false;
    }
  }

  Future<void> _confirmDeleteTransaction(
    BuildContext context,
    String transactionId,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text(
          'Are you sure you want to delete this transaction?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: BrandColor.brand11),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await AppScope.read(context).deleteTransaction(transactionId);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Transaction deleted.')));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(SupabaseService.formatError(e))));
    }
  }

  List<Widget> _buildScreens(AppState appState) {
    final businessNames = appState.businesses.map((b) => b.name).toList();
    final selectedBusinessName = appState.selectedBusiness?.name ?? '';
    final currencyCode = appState.currentCurrencyCode;

    return [
      _buildDashboardBody(appState, businessNames, selectedBusinessName),
      ProjectsScreen(
        businessName: selectedBusinessName,
        currency: currencyCode,
        businesses: businessNames,
        onBusinessChanged: appState.switchBusinessByName,
        onCreateBusiness: _openAddBusiness,
        onLogoTap: _openBusinessSettings,
        onMenuTap: () => _scaffoldKey.currentState?.openEndDrawer(),
      ),
      WalletsScreen(
        businessName: selectedBusinessName,
        currency: currencyCode,
        businesses: businessNames,
        onBusinessChanged: appState.switchBusinessByName,
        onCreateBusiness: _openAddBusiness,
        onLogoTap: _openBusinessSettings,
        onMenuTap: () => _scaffoldKey.currentState?.openEndDrawer(),
      ),
      PartiesScreen(
        businessName: selectedBusinessName,
        currency: currencyCode,
        businesses: businessNames,
        onBusinessChanged: appState.switchBusinessByName,
        onCreateBusiness: _openAddBusiness,
        onLogoTap: _openBusinessSettings,
        onMenuTap: () => _scaffoldKey.currentState?.openEndDrawer(),
      ),
    ];
  }

  Widget _buildDashboardBody(
    AppState appState,
    List<String> businessNames,
    String selectedBusinessName,
  ) {
    final currencyCode = appState.currentCurrencyCode;
    final chartData = appState.monthlyChartData;
    final txMaps = appState.transactions.map((tx) {
      return {
        'id': tx.id,
        'title': (tx.description?.trim().isNotEmpty == true)
            ? tx.description!
            : (tx.isIncome ? 'Income' : 'Expense'),
        'date': AppFormatters.ordinalDate(tx.occurredOn),
        'party': appState.partyNameById(tx.partyId),
        'category': appState.categoryNameById(tx.categoryId),
        'amount': AppFormatters.currency(tx.amount, currencyCode: currencyCode),
        'isIncome': tx.isIncome,
      };
    }).toList();

    return ColoredBox(
      color: BrandColor.brand1,
      child: Column(
        children: [
          // HEADER & TOTAL BALANCE
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomHeader(
                  businessName: selectedBusinessName,
                  currency: currencyCode,
                  businesses: businessNames,
                  onBusinessChanged: appState.switchBusinessByName,
                  onCreateBusiness: _openAddBusiness,
                  onLogoTap: _openBusinessSettings,
                  onMenuTap: () => _scaffoldKey.currentState?.openEndDrawer(),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Total Balance',
                  style: TextStyle(
                    fontSize: 13,
                    color: Gray_palette.gray11,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  AppFormatters.currency(
                    appState.totalBalance,
                    currencyCode: currencyCode,
                  ),
                  style: AppTypography.heading1,
                ),

                const SizedBox(height: 14),

                CustomeGraph(chartData: chartData),
              ],
            ),
          ),

          // INCOME AND EXPENSE BUTTONS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _openRecordTransaction('Income'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BrandColor.brand6,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    icon: const Icon(
                      CupertinoIcons.chevron_down_circle,
                      size: 20,
                    ),
                    label: const Text(
                      'Income',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _openRecordTransaction('Expense'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BrandColor.brand11,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    icon: const Icon(
                      CupertinoIcons.chevron_up_circle,
                      size: 20,
                    ),
                    label: const Text(
                      'Expense',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // RECENT TRANSACTIONS
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: _openAllTransactions,
                    borderRadius: BorderRadius.circular(8),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Transactions',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: BrandColor.brand1,
                          ),
                        ),
                        Icon(Icons.chevron_right, color: BrandColor.brand1),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: RefreshIndicator(
                      color: BrandColor.brand1,
                      onRefresh: appState.refreshBusinessData,
                      child: appState.isLoadingBusinessData && txMaps.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(
                                parent: BouncingScrollPhysics(),
                              ),
                              padding: const EdgeInsets.only(bottom: 20),
                              children: const [
                                SkeletonLoading(
                                  child: Column(
                                    children: [
                                      TransactionCardSkeleton(),
                                      SizedBox(height: 12),
                                      TransactionCardSkeleton(),
                                      SizedBox(height: 12),
                                      TransactionCardSkeleton(),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : txMaps.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(
                                parent: BouncingScrollPhysics(),
                              ),
                              children: const [
                                SizedBox(height: 48),
                                Center(
                                  child: Text(
                                    'No transactions yet.\nTap Income or Expense to record one.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Gray_palette.gray7,
                                      fontSize: 14,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(
                                parent: BouncingScrollPhysics(),
                              ),
                              padding: const EdgeInsets.only(bottom: 20),
                              itemCount: txMaps.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final tx = txMaps[index];
                                return GestureDetector(
                                  onLongPress: appState.canManageMembers
                                      ? () => _confirmDeleteTransaction(
                                          context,
                                          tx['id'] as String,
                                        )
                                      : null,
                                  child: TransactionCard(tx: tx),
                                );
                              },
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final screens = _buildScreens(appState);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        key: _scaffoldKey,
        resizeToAvoidBottomInset: false,
        backgroundColor: Colors.white,
        endDrawer: const DashboardDrawer(),
        body: SafeArea(
          bottom: false,
          child: PageView(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            onPageChanged: (index) {
              if (_isPageAnimating || index == _currentIndex) return;
              setState(() => _currentIndex = index);
            },
            children: screens
                .map((screen) => _KeepAlivePage(child: screen))
                .toList(),
          ),
        ),
        bottomNavigationBar: CustomBottomNavBar(
          currentIndex: _currentIndex,
          onTap: _onNavTap,
        ),
      ),
    );
  }
}

class _KeepAlivePage extends StatefulWidget {
  final Widget child;

  const _KeepAlivePage({required this.child});

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

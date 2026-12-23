import 'package:expense_tracker/constants/app_typography.dart';
import 'package:expense_tracker/screens/record_transaction_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/color.dart';
import 'add_business_screen.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import '../widgets/custom_header.dart';
import '../widgets/custome_graph.dart';
import '../widgets/dashboard_drawer.dart';
import '../widgets/transaction_card.dart';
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
  String selectedBusiness = 'Sylvorn Labs';

  final List<String> businesses = [
    'Sylvorn Labs',
    'Sylvorn Tech',
    'Sylvorn Global',
  ];

  final List<Map<String, dynamic>> transactions = const [
    {
      'title': '1st Milestone Payment',
      'date': '18th Apr 2026',
      'party': 'Acme Corp.',
      'category': 'E-Commerce Store',
      'amount': '\$1899',
      'isIncome': true,
    },
    {
      'title': '1st Milestone Payment',
      'date': '18th Apr 2026',
      'party': 'Acme Corp.',
      'category': 'E-Commerce Store',
      'amount': '\$1899',
      'isIncome': false,
    },
    {
      'title': '1st Milestone Payment',
      'date': '18th Apr 2026',
      'party': 'Acme Corp.',
      'category': 'E-Commerce Store',
      'amount': '\$1899',
      'isIncome': true,
    },
    {
      'title': '1st Milestone Payment',
      'date': '18th Apr 2026',
      'party': 'Acme Corp.',
      'category': 'E-Commerce Store',
      'amount': '\$1899',
      'isIncome': false,
    },
  ];

  final List chartData = const [
    {'month': 'Jan', 'income': 0.6, 'expense': 0.4},
    {'month': 'Feb', 'income': 0.8, 'expense': 0.5},
    {'month': 'Mar', 'income': 0.4, 'expense': 0.7},
    {'month': 'Apr', 'income': 0.9, 'expense': 0.3},
    {'month': 'May', 'income': 0.7, 'expense': 0.6},
    {'month': 'Jun', 'income': 0.85, 'expense': 0.4},
  ];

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
        builder: (_) => RecordTransactionScreen(
          initialTransactionType: type,
        ),
      ),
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

  List<Widget> get _screens => [
        _buildDashboardBody(),
        ProjectsScreen(
          businessName: selectedBusiness,
          businesses: businesses,
          onBusinessChanged: (value) {
            setState(() => selectedBusiness = value);
          },
          onMenuTap: () => _scaffoldKey.currentState?.openEndDrawer(),
        ),
        WalletsScreen(
          businessName: selectedBusiness,
          businesses: businesses,
          onBusinessChanged: (value) {
            setState(() => selectedBusiness = value);
          },
          onLogoTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const BusinessSettingsScreen(),
            ),
          ),
          onMenuTap: () => _scaffoldKey.currentState?.openEndDrawer(),
        ),
        PartiesScreen(
          businessName: selectedBusiness,
          businesses: businesses,
          onBusinessChanged: (value) {
            setState(() => selectedBusiness = value);
          },
          onLogoTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const BusinessSettingsScreen(),
            ),
          ),
          onMenuTap: () => _scaffoldKey.currentState?.openEndDrawer(),
        ),
      ];

  Widget _buildDashboardBody() {
    return ColoredBox(
      color: BrandColor.brand1,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          // HEADER & TOTAL BALANCE
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomHeader(
                    businessName: selectedBusiness,
                    businesses: businesses,
                    onBusinessChanged: (value) {
                      setState(() => selectedBusiness = value);
                    },
                    onCreateBusiness: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddBusinessScreen(),
                        ),
                      );
                    },
                    onLogoTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const BusinessSettingsScreen(),
                      ),
                    ),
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
                    '\$18,099.50',
                    style: AppTypography.heading1,
                  ),

                  const SizedBox(height: 14),

                  CustomeGraph(chartData: chartData),
                ],
              ),
            ),
          ),

          // INCOME AND EXPENSE BUTTONS
          SliverToBoxAdapter(
            child: Padding(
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
                      icon: const Icon(CupertinoIcons.chevron_down_circle, size: 20),
                      label: const Text(
                        'Income',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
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
                      icon: const Icon(CupertinoIcons.chevron_up_circle, size: 20),
                      label: const Text(
                        'Expense',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // RECENT TRANSACTIONS
          DecoratedSliver(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            sliver: SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              sliver: SliverMainAxisGroup(
                slivers: [
                  const SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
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
                        SizedBox(height: 14),
                      ],
                    ),
                  ),
                  SliverList.separated(
                    itemCount: transactions.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        TransactionCard(tx: transactions[index]),
                  ),
                ],
              ),
            ),
          ),

          const SliverFillRemaining(
            hasScrollBody: false,
            child: ColoredBox(color: Colors.white),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        key: _scaffoldKey,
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
            children: _screens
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

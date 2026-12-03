import 'package:expense_tracker/constants/app_typography.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/color.dart';
import '../widgets/custom_bottom_nav_bar.dart';
import '../widgets/custom_header.dart';
import '../widgets/custome_graph.dart';
import '../widgets/dashboard_drawer.dart';
import '../widgets/transaction_card.dart';
import 'business_settings_screen.dart';
import 'projects_screen.dart';
import 'wallets_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _currentIndex = 0;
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

  late AnimationController _pageAnimController;
  late Animation<double> _pageOpacity;
  late Animation<Offset> _pageSlide;

  @override
  void initState() {
    super.initState();
    _pageAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _pageOpacity = CurvedAnimation(
      parent: _pageAnimController,
      curve: Curves.easeOut,
    );
    _pageSlide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _pageAnimController,
      curve: Curves.easeOut,
    ));
    _pageAnimController.forward();
  }

  @override
  void dispose() {
    _pageAnimController.dispose();
    super.dispose();
  }

  void _onNavTap(int index) {
    if (index == _currentIndex) return;
    _pageAnimController.forward(from: 0);
    setState(() => _currentIndex = index);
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
        const _PlaceholderScreen(
          label: 'Members',
          icon: Icons.group_rounded,
        ),
      ];

  Widget _buildDashboardBody() {
    return ColoredBox(
      color: BrandColor.brand1,
      child: Column(
        children: [
          // HEADER & TOTAL BALANCE
          Container(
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

          // INCOME AND EXPENSE BUTTONS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {},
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
                    onPressed: () {},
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

          // RECENT TRANSACTIONS
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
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
                  const SizedBox(height: 14),
                  Expanded(
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.only(bottom: 20),
                      itemCount: transactions.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) =>
                          TransactionCard(tx: transactions[index]),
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
          child: FadeTransition(
            opacity: _pageOpacity,
            child: SlideTransition(
              position: _pageSlide,
              child: IndexedStack(
                index: _currentIndex,
                children: _screens,
              ),
            ),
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

class _PlaceholderScreen extends StatelessWidget {
  final String label;
  final IconData icon;

  const _PlaceholderScreen({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: BrandColor.brand1.withValues(alpha: 0.3)),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: BrandColor.brand1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Coming soon',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../models/transaction_record.dart';
import '../providers/app_state.dart';
import '../services/supabase_service.dart';
import '../utils/formatters.dart';
import '../widgets/skeleton_loading.dart';
import '../widgets/transaction_card.dart';

class AllTransactionsScreen extends StatefulWidget {
  const AllTransactionsScreen({super.key});

  @override
  State<AllTransactionsScreen> createState() => _AllTransactionsScreenState();
}

class _AllTransactionsScreenState extends State<AllTransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedType = 'All';
  bool _isLoadingMore = false;
  String? _loadError;

  static const int _pageSize = 100;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAllTransactions(AppState appState) async {
    final business = appState.selectedBusiness;
    if (business == null) return;

    setState(() {
      _isLoadingMore = true;
      _loadError = null;
    });

    try {
      var limit = _pageSize;
      List<TransactionRecord> fetched;
      while (true) {
        fetched = await appState.fetchAllTransactions(
          businessId: business.id,
          limit: limit,
        );
        if (fetched.length < limit) break;
        limit *= 2;
      }
      if (!mounted) return;
      setState(() {
        appState.transactions = fetched;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadError = SupabaseService.formatError(e));
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _confirmDeleteTransaction(String transactionId) async {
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
    if (confirmed != true || !mounted) return;

    try {
      await AppScope.read(context).deleteTransaction(transactionId);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Transaction deleted.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(SupabaseService.formatError(e))));
    }
  }

  List<TransactionRecord> _filteredTransactions(AppState appState) {
    final query = _searchController.text.trim().toLowerCase();
    return appState.transactions.where((tx) {
      final matchesType =
          _selectedType == 'All' ||
          (_selectedType == 'Income' && tx.isIncome) ||
          (_selectedType == 'Expense' && !tx.isIncome);
      if (!matchesType) return false;
      if (query.isEmpty) return true;

      final searchable = [
        tx.description ?? '',
        AppFormatters.ordinalDate(tx.occurredOn),
        appState.partyNameById(tx.partyId),
        appState.categoryNameById(tx.categoryId),
        appState.projectNameById(tx.projectId),
      ].join(' ').toLowerCase();
      return searchable.contains(query);
    }).toList();
  }

  Map<String, dynamic> _transactionCardData(
    AppState appState,
    TransactionRecord tx,
  ) {
    return {
      'id': tx.id,
      'title': (tx.description?.trim().isNotEmpty == true)
          ? tx.description!
          : (tx.isIncome ? 'Income' : 'Expense'),
      'date': AppFormatters.ordinalDate(tx.occurredOn),
      'party': appState.partyNameById(tx.partyId),
      'category': appState.categoryNameById(tx.categoryId),
      'amount': AppFormatters.currency(
        tx.amount,
        currencyCode: appState.currentCurrencyCode,
      ),
      'isIncome': tx.isIncome,
    };
  }

  Widget _roundButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(icon, color: AppColor.primary, size: 21),
        ),
      ),
    );
  }

  void _showTypeFilter() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Gray_palette.gray4,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Filter Transactions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: BrandColor.brand1,
                ),
              ),
              const SizedBox(height: 16),
              ...['All', 'Income', 'Expense'].map((type) {
                final selected = _selectedType == type;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      setState(() => _selectedType = type);
                      Navigator.pop(sheetContext);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? Gray_palette.gray1 : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: selected
                              ? BrandColor.brand1
                              : Gray_palette.gray4,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              type,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: BrandColor.brand1,
                              ),
                            ),
                          ),
                          if (selected)
                            const Icon(
                              Icons.check_circle_rounded,
                              color: BrandColor.brand7,
                              size: 22,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final transactions = _filteredTransactions(appState);
    final isLoading = appState.isLoadingBusinessData || _isLoadingMore;

    return Scaffold(
      backgroundColor: AppColor.primary,
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'All Transactions',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F7F2),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(fontSize: 14),
                        decoration: const InputDecoration(
                          hintText: 'Search Transactions',
                          hintStyle: TextStyle(fontSize: 14),
                          prefixIcon: Icon(
                            Icons.search,
                            color: AppColor.primary,
                            size: 21,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 13),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _roundButton(icon: Icons.tune, onTap: _showTypeFilter),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: RefreshIndicator(
                  color: AppColor.primary,
                  onRefresh: () => _loadAllTransactions(appState),
                  child: isLoading && transactions.isEmpty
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
                      : _loadError != null && transactions.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          children: [
                            const SizedBox(height: 120),
                            Center(
                              child: Text(
                                _loadError!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        )
                      : transactions.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          children: const [
                            SizedBox(height: 120),
                            Center(
                              child: Text(
                                'No transactions found',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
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
                          itemCount: transactions.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final tx = transactions[index];
                            final cardData = _transactionCardData(appState, tx);
                            return GestureDetector(
                              onLongPress: appState.canManageMembers
                                  ? () => _confirmDeleteTransaction(tx.id)
                                  : null,
                              child: TransactionCard(tx: cardData),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../models/account.dart';
import '../providers/app_state.dart';
import '../services/supabase_service.dart';
import '../utils/formatters.dart';
import '../widgets/account_card.dart';
import '../widgets/account_filter_sheet.dart';
import '../widgets/custom_header.dart';
import '../widgets/skeleton_loading.dart';
import 'add_account_screen.dart';

class WalletsScreen extends StatefulWidget {
  final String? businessName;
  final String? currency;
  final List<String>? businesses;
  final ValueChanged<String>? onBusinessChanged;
  final VoidCallback? onCreateBusiness;
  final VoidCallback? onLogoTap;
  final VoidCallback? onMenuTap;

  const WalletsScreen({
    super.key,
    this.businessName,
    this.currency,
    this.businesses,
    this.onBusinessChanged,
    this.onCreateBusiness,
    this.onLogoTap,
    this.onMenuTap,
  });

  @override
  State<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends State<WalletsScreen> {
  final TextEditingController searchController = TextEditingController();

  DateTimeRange? selectedDateRange;
  String selectedKind = 'All';
  String selectedArchive = 'All';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Account> _filtered(List<Account> accounts) {
    final query = searchController.text.trim().toLowerCase();

    return accounts.where((account) {
      final matchesSearch =
          account.name.toLowerCase().contains(query) ||
          account.kindLabel.toLowerCase().contains(query);
      final matchesKind =
          selectedKind == 'All' || account.kindLabel == selectedKind;

      final matchesArchive =
          selectedArchive == 'All' ||
          (selectedArchive == 'Archived' && account.isArchived) ||
          (selectedArchive == 'Active' && !account.isArchived);

      bool matchesDate = true;
      if (selectedDateRange != null) {
        final created = account.createdAt;
        final start = DateTime(
          selectedDateRange!.start.year,
          selectedDateRange!.start.month,
          selectedDateRange!.start.day,
        );
        final end = DateTime(
          selectedDateRange!.end.year,
          selectedDateRange!.end.month,
          selectedDateRange!.end.day,
          23,
          59,
          59,
        );
        matchesDate = !created.isBefore(start) && !created.isAfter(end);
      }

      return matchesSearch && matchesKind && matchesArchive && matchesDate;
    }).toList();
  }

  void showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AccountFilterSheet(
        initialDateRange: selectedDateRange,
        initialType: selectedKind,
        initialArchive: selectedArchive,
        onApply: (dateRange, type, archive) {
          setState(() {
            selectedDateRange = dateRange;
            selectedKind = type;
            selectedArchive = archive;
          });
        },
      ),
    );
  }

  void showAccountDetails(AppState appState, Account account) {
    final currencyCode = appState.currentCurrencyCode;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                account.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColor.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text('Account Type: ${account.kindLabel}'),
              const SizedBox(height: 8),
              Text(
                'Current Balance: ${AppFormatters.currency(account.currentBalance, currencyCode: currencyCode)}',
              ),
              const SizedBox(height: 8),
              Text(
                'Opening Balance: ${AppFormatters.currency(account.openingBalance, currencyCode: currencyCode)}',
              ),
              const SizedBox(height: 8),
              Text('State: ${account.isArchived ? 'Archived' : 'Active'}'),
              const SizedBox(height: 20),
              if (appState.canWrite)
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColor.primary,
                      side: const BorderSide(color: AppColor.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    onPressed: () async {
                      Navigator.pop(sheetContext);
                      try {
                        await appState.toggleAccountArchived(account);
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(SupabaseService.formatError(e)),
                          ),
                        );
                      }
                    },
                    child: Text(
                      account.isArchived
                          ? 'Unarchive Account'
                          : 'Archive Account',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              if (appState.canManageMembers) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: BrandColor.brand11,
                      side: const BorderSide(color: BrandColor.brand11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    onPressed: () async {
                      Navigator.pop(sheetContext);
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          backgroundColor: Colors.white,
                          title: const Text('Delete Account?'),
                          content: Text(
                            'Are you sure you want to delete "${account.name}"? '
                            'This cannot be undone.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, true),
                              style: TextButton.styleFrom(
                                foregroundColor: BrandColor.brand11,
                              ),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                      if (confirmed != true || !mounted) return;
                      try {
                        await appState.deleteAccount(account.id);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Account deleted.')),
                        );
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(SupabaseService.formatError(e)),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.delete_outline, size: 20),
                    label: const Text(
                      'Delete Account',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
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

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final activeBusiness =
        widget.businessName ?? appState.selectedBusiness?.name ?? '';
    final availableBusinesses =
        widget.businesses ?? appState.businesses.map((b) => b.name).toList();
    final currencyCode = widget.currency ?? appState.currentCurrencyCode;
    final filteredAccounts = _filtered(appState.accounts);

    return Scaffold(
      backgroundColor: AppColor.primary,

      // HEADER
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(76),
        child: Container(
          color: Colors.white,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: CustomHeader(
                businessName: activeBusiness,
                currency: currencyCode,
                logoIcon: Icons.account_balance_wallet,
                businesses: availableBusinesses,
                onBusinessChanged:
                    widget.onBusinessChanged ?? appState.switchBusinessByName,
                onCreateBusiness: widget.onCreateBusiness,
                onLogoTap: widget.onLogoTap,
                onMenuTap: widget.onMenuTap,
              ),
            ),
          ),
        ),
      ),

      // BODY
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
        child: Column(
          children: [
            // SEARCH, FILTER & ADD ACCOUNT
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
                      controller: searchController,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: 'Search Accounts',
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
                _roundButton(icon: Icons.tune, onTap: showFilterSheet),
                const SizedBox(width: 10),
                _roundButton(
                  icon: Icons.add_card_outlined,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddAccountScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 18),

            // ACCOUNTS LIST
            Expanded(
              child: RefreshIndicator(
                color: AppColor.primary,
                onRefresh: appState.refreshBusinessData,
                child:
                    appState.isLoadingBusinessData && filteredAccounts.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: const EdgeInsets.only(bottom: 20),
                        children: const [
                          SkeletonLoading(
                            child: Column(
                              children: [
                                ListCardSkeleton(),
                                SizedBox(height: 18),
                                ListCardSkeleton(),
                                SizedBox(height: 18),
                                ListCardSkeleton(),
                              ],
                            ),
                          ),
                        ],
                      )
                    : filteredAccounts.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 120),
                          Center(
                            child: Text(
                              'No accounts found',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: filteredAccounts.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 18),
                        itemBuilder: (context, index) {
                          final account = filteredAccounts[index];
                          return AccountCard(
                            currencyCode: currencyCode,
                            account: {
                              'name': account.name,
                              'kind': account.kindLabel,
                              'balance': account.currentBalance,
                              'openingBalance': account.openingBalance,
                              'createdAt': account.createdAt,
                              'isArchived': account.isArchived,
                            },
                            onTap: () => showAccountDetails(appState, account),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

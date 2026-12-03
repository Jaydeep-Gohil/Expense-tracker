import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../widgets/account_card.dart';
import '../widgets/account_filter_sheet.dart';
import '../widgets/custom_header.dart';

class WalletsScreen extends StatefulWidget {
  final String? businessName;
  final List<String>? businesses;
  final ValueChanged<String>? onBusinessChanged;
  final VoidCallback? onLogoTap;
  final VoidCallback? onMenuTap;

  const WalletsScreen({
    super.key,
    this.businessName,
    this.businesses,
    this.onBusinessChanged,
    this.onLogoTap,
    this.onMenuTap,
  });

  @override
  State<WalletsScreen> createState() => _WalletsScreenState();
}
class _WalletsScreenState extends State<WalletsScreen> {
  static const List<String> _defaultBusinesses = [
    'Sylvorn Labs',
    'Sylvorn Tech',
    'Sylvorn Global',
  ];

  static const List<String> _accountKinds = [
    'Bank Account',
    'Cash',
    'Credit Card',
    'Digital Wallet',
    'Other',
  ];

  final TextEditingController searchController = TextEditingController();
  final TextEditingController accountNameController = TextEditingController();
  final TextEditingController openingBalanceController =
      TextEditingController();

  String _selectedBusiness = 'Sylvorn Labs';
  DateTimeRange? selectedDateRange;
  String selectedKind = 'All';
  String selectedArchive = 'All';

  final List<Map<String, dynamic>> accounts = [
    {
      'name': 'Kotak Mahindra Bank',
      'kind': 'Bank Account',
      'balance': 1899,
      'openingBalance': 918,
      'createdAt': DateTime(2026, 1, 10),
      'isArchived': false,
      'icon': Icons.account_balance_outlined,
    },
    {
      'name': 'Pocket Wallet',
      'kind': 'Cash',
      'balance': 1899,
      'openingBalance': 918,
      'createdAt': DateTime(2026, 2, 14),
      'isArchived': false,
      'icon': Icons.payments_outlined,
    },
    {
      'name': 'Kotak White Reserve Credit Card',
      'kind': 'Credit Card',
      'balance': 1899,
      'openingBalance': 918,
      'createdAt': DateTime(2026, 4, 18),
      'isArchived': false,
      'icon': Icons.credit_card_outlined,
    },
    {
      'name': 'PayTm',
      'kind': 'Digital Wallet',
      'balance': 1899,
      'openingBalance': 918,
      'createdAt': DateTime(2026, 6, 1),
      'isArchived': false,
      'icon': Icons.account_balance_wallet_outlined,
    },
    {
      'name': 'Miscellaneous',
      'kind': 'Other',
      'balance': 1899,
      'openingBalance': 918,
      'createdAt': DateTime(2026, 8, 15),
      'isArchived': false,
      'icon': Icons.savings_outlined,
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    accountNameController.dispose();
    openingBalanceController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredAccounts {
    final query = searchController.text.trim().toLowerCase();

    return accounts.where((account) {
      final matchesSearch =
          account['name'].toString().toLowerCase().contains(query) ||
              account['kind'].toString().toLowerCase().contains(query);
      final matchesKind =
          selectedKind == 'All' || account['kind'] == selectedKind;

      final isArchived = account['isArchived'] == true;
      final matchesArchive = selectedArchive == 'All' ||
          (selectedArchive == 'Archived' && isArchived) ||
          (selectedArchive == 'Active' && !isArchived);

      bool matchesDate = true;
      if (selectedDateRange != null) {
        final created = account['createdAt'] as DateTime;
        final start = DateTime(
          selectedDateRange!.start.year,
          selectedDateRange!.start.month,
          selectedDateRange!.start.day,
        );
        final end = DateTime(
          selectedDateRange!.end.year,
          selectedDateRange!.end.month,
          selectedDateRange!.end.day,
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

  void showAddAccountDialog() {
    accountNameController.clear();
    openingBalanceController.clear();
    String newAccountKind = _accountKinds.first;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: const Text(
                'Add New Account',
                style: TextStyle(
                  color: AppColor.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: accountNameController,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'Enter account name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: newAccountKind,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: _accountKinds.map((kind) {
                      return DropdownMenuItem<String>(
                        value: kind,
                        child: Text(kind),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => newAccountKind = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: openingBalanceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Opening balance',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final name = accountNameController.text.trim();
                    if (name.isEmpty) return;
                    final parsedBalance =
                        double.tryParse(openingBalanceController.text.trim()) ??
                            0;
                    final now = DateTime.now();
                    final today = DateTime(now.year, now.month, now.day);
                    setState(() {
                      accounts.insert(0, {
                        'name': name,
                        'kind': newAccountKind,
                        'balance': parsedBalance,
                        'openingBalance': parsedBalance,
                        'createdAt': today,
                        'isArchived': false,
                        'icon': AccountCard.iconForKind(newAccountKind),
                      });
                    });
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Add Account'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void showAccountDetails(Map<String, dynamic> account) {
    final isArchived = account['isArchived'] == true;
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
                account['name'] as String,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColor.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text('Account Type: ${account['kind']}'),
              const SizedBox(height: 8),
              Text('Current Balance: \$${account['balance']}'),
              const SizedBox(height: 8),
              Text('Opening Balance: \$${account['openingBalance']}'),
              const SizedBox(height: 8),
              Text('State: ${isArchived ? 'Archived' : 'Active'}'),
              const SizedBox(height: 20),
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
                  onPressed: () {
                    setState(() {
                      account['isArchived'] = !isArchived;
                    });
                    Navigator.pop(sheetContext);
                  },
                  child: Text(
                    isArchived ? 'Unarchive Account' : 'Archive Account',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _roundButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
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
    final activeBusiness = widget.businessName ?? _selectedBusiness;
    final availableBusinesses = widget.businesses ?? _defaultBusinesses;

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
                logoIcon: Icons.account_balance_wallet,
                businesses: availableBusinesses,
                onBusinessChanged: (value) {
                  if (widget.onBusinessChanged != null) {
                    widget.onBusinessChanged!(value);
                  } else {
                    setState(() => _selectedBusiness = value);
                  }
                },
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
                  onTap: showAddAccountDialog,
                ),
              ],
            ),

            const SizedBox(height: 18),

            // ACCOUNTS LIST
            Expanded(
              child: filteredAccounts.isEmpty
                  ? const Center(
                      child: Text(
                        'No accounts found',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 20),
                      itemCount: filteredAccounts.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 18),
                      itemBuilder: (context, index) {
                        final account = filteredAccounts[index];
                        return AccountCard(
                          account: account,
                          onTap: () => showAccountDetails(account),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

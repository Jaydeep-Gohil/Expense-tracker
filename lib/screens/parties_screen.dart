import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../widgets/custom_header.dart';
import '../widgets/party_card.dart';
import '../widgets/party_filter_sheet.dart';

class PartiesScreen extends StatefulWidget {
  final String? businessName;
  final List<String>? businesses;
  final ValueChanged<String>? onBusinessChanged;
  final VoidCallback? onLogoTap;
  final VoidCallback? onMenuTap;

  const PartiesScreen({
    super.key,
    this.businessName,
    this.businesses,
    this.onBusinessChanged,
    this.onLogoTap,
    this.onMenuTap,
  });

  @override
  State<PartiesScreen> createState() => _PartiesScreenState();
}

class _PartiesScreenState extends State<PartiesScreen> {
  static const List<String> _defaultBusinesses = [
    'Sylvorn Labs',
    'Sylvorn Tech',
    'Sylvorn Global',
  ];

  static const List<String> _partyKinds = [
    'Customer',
    'Vendor / Supplier',
    'Employee',
    'Other',
  ];

  final TextEditingController searchController = TextEditingController();
  final TextEditingController partyNameController = TextEditingController();
  final TextEditingController partyPhoneController = TextEditingController();
  final TextEditingController partyEmailController = TextEditingController();

  String _selectedBusiness = 'Sylvorn Labs';
  DateTimeRange? selectedDateRange;
  String selectedKind = 'All';
  String selectedArchive = 'All';

  final List<Map<String, dynamic>> parties = [
    {
      'name': 'Jenil Desai',
      'kind': 'Customer',
      'phone': '+91 97377 53131',
      'email': 'jenil.desai@labs.sylvorn.com',
      'createdAt': DateTime(2026, 1, 10),
      'isArchived': false,
      'icon': Icons.account_balance_outlined,
    },
    {
      'name': 'Parth Kachhela',
      'kind': 'Vendor / Supplier',
      'phone': '+91 97377 53131',
      'email': 'jenil.desai@labs.sylvorn.com',
      'createdAt': DateTime(2026, 2, 14),
      'isArchived': false,
      'icon': Icons.account_balance_outlined,
    },
    {
      'name': 'Jaydeep Gohil',
      'kind': 'Employee',
      'phone': '+91 97377 53131',
      'email': 'jenil.desai@labs.sylvorn.com',
      'createdAt': DateTime(2026, 4, 18),
      'isArchived': false,
      'icon': Icons.account_box_outlined,
    },
    {
      'name': 'Keval Chauhan',
      'kind': 'Other',
      'phone': '+91 97377 53131',
      'email': 'jenil.desai@labs.sylvorn.com',
      'createdAt': DateTime(2026, 6, 1),
      'isArchived': false,
      'icon': Icons.account_balance_outlined,
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    partyNameController.dispose();
    partyPhoneController.dispose();
    partyEmailController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredParties {
    final query = searchController.text.trim().toLowerCase();

    return parties.where((party) {
      final matchesSearch =
          party['name'].toString().toLowerCase().contains(query) ||
              party['kind'].toString().toLowerCase().contains(query) ||
              party['phone'].toString().toLowerCase().contains(query) ||
              party['email'].toString().toLowerCase().contains(query);
      final matchesKind =
          selectedKind == 'All' || party['kind'] == selectedKind;

      final isArchived = party['isArchived'] == true;
      final matchesArchive = selectedArchive == 'All' ||
          (selectedArchive == 'Archived' && isArchived) ||
          (selectedArchive == 'Active' && !isArchived);

      bool matchesDate = true;
      if (selectedDateRange != null) {
        final created = party['createdAt'] as DateTime;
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
      builder: (_) => PartyFilterSheet(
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

  void showAddPartyDialog() {
    partyNameController.clear();
    partyPhoneController.clear();
    partyEmailController.clear();
    String newPartyKind = _partyKinds.first;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              title: const Text(
                'Add New Party',
                style: TextStyle(
                  color: AppColor.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: partyNameController,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'Enter name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: newPartyKind,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: _partyKinds.map((kind) {
                      return DropdownMenuItem<String>(
                        value: kind,
                        child: Text(kind),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => newPartyKind = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: partyPhoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      hintText: 'Phone number',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: partyEmailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: 'Email address',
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
                    final name = partyNameController.text.trim();
                    if (name.isEmpty) return;
                    final phone = partyPhoneController.text.trim();
                    final email = partyEmailController.text.trim();
                    final now = DateTime.now();
                    final today = DateTime(now.year, now.month, now.day);
                    setState(() {
                      parties.insert(0, {
                        'name': name,
                        'kind': newPartyKind,
                        'phone': phone.isEmpty ? 'Not set' : phone,
                        'email': email.isEmpty ? 'Not set' : email,
                        'createdAt': today,
                        'isArchived': false,
                        'icon': PartyCard.iconForKind(newPartyKind),
                      });
                    });
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Add Party'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void showPartyDetails(Map<String, dynamic> party) {
    final isArchived = party['isArchived'] == true;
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
                party['name'] as String,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColor.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text('Type: ${party['kind']}'),
              const SizedBox(height: 8),
              Text('Phone: ${party['phone']}'),
              const SizedBox(height: 8),
              Text('Email: ${party['email']}'),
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
                      party['isArchived'] = !isArchived;
                    });
                    Navigator.pop(sheetContext);
                  },
                  child: Text(
                    isArchived ? 'Unarchive Party' : 'Archive Party',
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
                logoIcon: Icons.group,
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
            // SEARCH, FILTER & ADD PARTY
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
                  icon: Icons.person_add_alt_1_outlined,
                  onTap: showAddPartyDialog,
                ),
              ],
            ),

            const SizedBox(height: 18),

            // PARTIES LIST
            Expanded(
              child: filteredParties.isEmpty
                  ? const Center(
                      child: Text(
                        'No accounts found',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 20),
                      itemCount: filteredParties.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 18),
                      itemBuilder: (context, index) {
                        final party = filteredParties[index];
                        return PartyCard(
                          party: party,
                          onTap: () => showPartyDetails(party),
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

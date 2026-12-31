import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../models/party.dart';
import '../providers/app_state.dart';
import '../services/supabase_service.dart';
import '../widgets/custom_header.dart';
import '../widgets/party_card.dart';
import '../widgets/party_filter_sheet.dart';
import 'create_party_screen.dart';

class PartiesScreen extends StatefulWidget {
  final String? businessName;
  final String? currency;
  final List<String>? businesses;
  final ValueChanged<String>? onBusinessChanged;
  final VoidCallback? onCreateBusiness;
  final VoidCallback? onLogoTap;
  final VoidCallback? onMenuTap;

  const PartiesScreen({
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
  State<PartiesScreen> createState() => _PartiesScreenState();
}

class _PartiesScreenState extends State<PartiesScreen> {
  final TextEditingController searchController = TextEditingController();

  DateTimeRange? selectedDateRange;
  String selectedKind = 'All';
  String selectedArchive = 'All';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Party> _filtered(List<Party> parties) {
    final query = searchController.text.trim().toLowerCase();

    return parties.where((party) {
      final matchesSearch = party.name.toLowerCase().contains(query) ||
          party.typeLabel.toLowerCase().contains(query) ||
          (party.phone?.toLowerCase().contains(query) ?? false) ||
          (party.email?.toLowerCase().contains(query) ?? false);
      final matchesKind =
          selectedKind == 'All' || party.typeLabel == selectedKind;

      // Parties table only exposes non-deleted rows (soft-deleted via deleted_at).
      final matchesArchive =
          selectedArchive == 'All' || selectedArchive == 'Active';

      bool matchesDate = true;
      if (selectedDateRange != null) {
        final created = party.createdAt;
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

  void showPartyDetails(AppState appState, Party party) {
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
                party.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColor.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text('Type: ${party.typeLabel}'),
              if (party.phone?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 8),
                Text('Phone: ${party.phone}'),
              ],
              if (party.email?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 8),
                Text('Email: ${party.email}'),
              ],
              if (party.address?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 8),
                Text('Address: ${party.address}'),
              ],
              if (party.notes?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 8),
                Text('Notes: ${party.notes}'),
              ],
              const SizedBox(height: 20),
              if (appState.canManageMembers)
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: BrandColor.brand11,
                      side: const BorderSide(color: BrandColor.brand11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    onPressed: () async {
                      Navigator.pop(sheetContext);
                      try {
                        await appState.deleteParty(party.id);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Party deleted.')),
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
                    child: const Text(
                      'Delete Party',
                      style: TextStyle(fontWeight: FontWeight.w600),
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
    final appState = AppScope.of(context);
    final activeBusiness =
        widget.businessName ?? appState.selectedBusiness?.name ?? '';
    final availableBusinesses = widget.businesses ??
        appState.businesses.map((b) => b.name).toList();
    final currencyCode = widget.currency ?? appState.currentCurrencyCode;
    final filteredParties = _filtered(appState.parties);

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
                logoIcon: Icons.group,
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
                        hintText: 'Search Parties',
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
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CreatePartyScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 18),

            // PARTIES LIST
            Expanded(
              child: RefreshIndicator(
                color: AppColor.primary,
                onRefresh: appState.refreshBusinessData,
                child: filteredParties.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 120),
                          Center(
                            child: Text(
                              'No parties found',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 16),
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: filteredParties.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 18),
                        itemBuilder: (context, index) {
                          final party = filteredParties[index];
                          return PartyCard(
                            party: {
                              'name': party.name,
                              'kind': party.typeLabel,
                              'phone': party.phone ?? '',
                              'email': party.email ?? '',
                              'createdAt': party.createdAt,
                            },
                            onTap: () => showPartyDetails(appState, party),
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

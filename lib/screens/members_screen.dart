import 'package:flutter/material.dart';

import '../constants/color.dart';
import 'create_party_screen.dart';
import '../widgets/member_card.dart';
import '../widgets/member_filter_sheet.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  final TextEditingController searchController = TextEditingController();

  DateTimeRange? selectedDateRange;
  String selectedRole = 'All';
  String selectedArchive = 'All';

  final List<Map<String, dynamic>> members = [
    {
      'email': 'jenil.desai@labs.sylvorn.com',
      'joinedDate': '9th Nov 2026',
      'role': 'Owner',
      'createdAt': DateTime(2026, 11, 9),
      'isArchived': false,
      'icon': Icons.workspace_premium_outlined,
    },
    {
      'email': 'jenil.desai@labs.sylvorn.com',
      'joinedDate': '9th Nov 2026',
      'role': 'Admin',
      'createdAt': DateTime(2026, 11, 9),
      'isArchived': false,
      'icon': Icons.admin_panel_settings_outlined,
    },
    {
      'email': 'jenil.desai@labs.sylvorn.com',
      'joinedDate': '9th Nov 2026',
      'role': 'Member',
      'createdAt': DateTime(2026, 11, 9),
      'isArchived': false,
      'icon': Icons.account_box_outlined,
    },
    {
      'email': 'jenil.desai@labs.sylvorn.com',
      'joinedDate': '9th Nov 2026',
      'role': 'Viewer',
      'createdAt': DateTime(2026, 11, 9),
      'isArchived': false,
      'icon': Icons.visibility_outlined,
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredMembers {
    final query = searchController.text.trim().toLowerCase();

    return members.where((member) {
      final matchesSearch =
          member['email'].toString().toLowerCase().contains(query) ||
              member['role'].toString().toLowerCase().contains(query) ||
              member['joinedDate'].toString().toLowerCase().contains(query);
      final matchesRole =
          selectedRole == 'All' || member['role'] == selectedRole;

      final isArchived = member['isArchived'] == true;
      final matchesArchive = selectedArchive == 'All' ||
          (selectedArchive == 'Archived' && isArchived) ||
          (selectedArchive == 'Active' && !isArchived);

      bool matchesDate = true;
      if (selectedDateRange != null) {
        final created = member['createdAt'] as DateTime;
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

      return matchesSearch && matchesRole && matchesArchive && matchesDate;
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
      builder: (_) => MemberFilterSheet(
        initialDateRange: selectedDateRange,
        initialRole: selectedRole,
        initialArchive: selectedArchive,
        onApply: (dateRange, role, archive) {
          setState(() {
            selectedDateRange = dateRange;
            selectedRole = role;
            selectedArchive = archive;
          });
        },
      ),
    );
  }

  void showMemberDetails(Map<String, dynamic> member) {
    final isArchived = member['isArchived'] == true;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColor.primary,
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
                member['email'] as String,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColor.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text('Role: ${member['role']}'),
              const SizedBox(height: 8),
              Text('Joined: ${member['joinedDate']}'),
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
                      member['isArchived'] = !isArchived;
                    });
                    Navigator.pop(sheetContext);
                  },
                  child: Text(
                    isArchived ? 'Unarchive Member' : 'Archive Member',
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
    return Scaffold(
      backgroundColor: AppColor.primary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            children: [
              // SEARCH, FILTER & ADD MEMBER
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
                          hintText: 'Search Members',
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

              // MEMBERS LIST
              Expanded(
                child: filteredMembers.isEmpty
                    ? const Center(
                        child: Text(
                          'No members found',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: filteredMembers.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 18),
                        itemBuilder: (context, index) {
                          final member = filteredMembers[index];
                          return MemberCard(
                            member: member,
                            onTap: () => showMemberDetails(member),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

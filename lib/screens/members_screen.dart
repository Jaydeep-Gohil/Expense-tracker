import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../models/business.dart';
import '../providers/app_state.dart';
import '../services/supabase_service.dart';
import '../utils/formatters.dart';
import '../widgets/add_member_sheet.dart';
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

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<BusinessMember> _filtered(List<BusinessMember> members) {
    final query = searchController.text.trim().toLowerCase();

    return members.where((member) {
      final matchesSearch =
          member.displayEmail.toLowerCase().contains(query) ||
          member.roleLabel.toLowerCase().contains(query) ||
          (member.fullName?.toLowerCase().contains(query) ?? false);
      final matchesRole =
          selectedRole == 'All' || member.roleLabel == selectedRole;

      // business_members rows are active memberships (no archived column).
      final matchesArchive =
          selectedArchive == 'All' || selectedArchive == 'Active';

      bool matchesDate = true;
      if (selectedDateRange != null) {
        final created = member.joinedAt;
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

  Future<void> _showInviteSheet(AppState appState) async {
    final result = await AddMemberSheet.show(context);
    if (result == null || !mounted) return;

    try {
      await appState.addMemberByEmail(email: result.email, role: result.role);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added ${result.email} as ${result.role}!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(SupabaseService.formatError(e))));
    }
  }

  void showMemberDetails(AppState appState, BusinessMember member) {
    final canEdit = appState.canManageMembers && member.role != 'owner';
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
                member.displayEmail,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColor.primary,
                ),
              ),
              const SizedBox(height: 12),
              if (member.fullName?.trim().isNotEmpty == true) ...[
                Text('Name: ${member.fullName}'),
                const SizedBox(height: 6),
              ],
              Text('Role: ${member.roleLabel}'),
              const SizedBox(height: 6),
              Text('Joined: ${AppFormatters.ordinalDate(member.joinedAt)}'),
              if (canEdit) ...[
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  children: ['admin', 'member', 'viewer'].map((role) {
                    final isCurrent = member.role == role;
                    return ChoiceChip(
                      label: Text(
                        '${role[0].toUpperCase()}${role.substring(1)}',
                      ),
                      selected: isCurrent,
                      selectedColor: AppColor.primary,
                      labelStyle: TextStyle(
                        color: isCurrent ? Colors.white : AppColor.primary,
                      ),
                      onSelected: (_) async {
                        Navigator.pop(sheetContext);
                        if (isCurrent) return;
                        try {
                          await appState.updateMemberRole(member.id, role);
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(SupabaseService.formatError(e)),
                            ),
                          );
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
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
                        await appState.removeMember(member.id);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Member removed.')),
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
                      'Remove Member',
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
    final filteredMembers = _filtered(appState.members);

    return Scaffold(
      backgroundColor: AppColor.primary,
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Members',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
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
                  if (appState.canManageMembers) ...[
                    const SizedBox(width: 10),
                    _roundButton(
                      icon: Icons.person_add_alt_1_outlined,
                      onTap: () => _showInviteSheet(appState),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 18),

              // MEMBERS LIST
              Expanded(
                child: RefreshIndicator(
                  color: AppColor.primary,
                  onRefresh: appState.refreshBusinessData,
                  child: filteredMembers.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 120),
                            Center(
                              child: Text(
                                'No members found',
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
                          itemCount: filteredMembers.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 18),
                          itemBuilder: (context, index) {
                            final member = filteredMembers[index];
                            return MemberCard(
                              member: {
                                'email': member.displayEmail,
                                'joinedDate':
                                    '${member.roleLabel} • ${AppFormatters.ordinalDate(member.joinedAt)}',
                                'role': member.roleLabel,
                                'createdAt': member.joinedAt,
                              },
                              onTap: () => showMemberDetails(appState, member),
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

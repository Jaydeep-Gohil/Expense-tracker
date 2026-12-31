import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../models/project.dart';
import '../providers/app_state.dart';
import '../services/supabase_service.dart';
import '../utils/formatters.dart';
import '../widgets/custom_header.dart';
import '../widgets/project_card.dart';
import '../widgets/skeleton_loading.dart';
import '../widgets/project_filter_sheet.dart';
import 'create_project_screen.dart';

class ProjectsScreen extends StatefulWidget {
  final String? businessName;
  final String? currency;
  final List<String>? businesses;
  final ValueChanged<String>? onBusinessChanged;
  final VoidCallback? onCreateBusiness;
  final VoidCallback? onLogoTap;
  final VoidCallback? onMenuTap;

  const ProjectsScreen({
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
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final TextEditingController searchController = TextEditingController();

  DateTimeRange? selectedDateRange;
  String selectedStatus = 'All';
  String selectedArchive = 'All';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  IconData _iconForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'closed':
        return Icons.check_circle_outline;
      case 'archived':
        return Icons.archive_outlined;
      default:
        return Icons.folder_copy_outlined;
    }
  }

  List<Project> _filtered(List<Project> projects) {
    final query = searchController.text.trim().toLowerCase();

    return projects.where((project) {
      final matchesSearch =
          project.name.toLowerCase().contains(query) ||
          (project.description?.toLowerCase().contains(query) ?? false);
      final matchesStatus =
          selectedStatus == 'All' || project.statusLabel == selectedStatus;

      final matchesArchive =
          selectedArchive == 'All' ||
          (selectedArchive == 'Archived' && project.isArchived) ||
          (selectedArchive == 'Active' && !project.isArchived);

      bool matchesDate = true;
      if (selectedDateRange != null) {
        final created = project.createdAt;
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

      return matchesSearch && matchesStatus && matchesArchive && matchesDate;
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
      builder: (_) => ProjectFilterSheet(
        initialDateRange: selectedDateRange,
        initialStatus: selectedStatus,
        initialArchive: selectedArchive,
        onApply: (dateRange, status, archive) {
          setState(() {
            selectedDateRange = dateRange;
            selectedStatus = status;
            selectedArchive = archive;
          });
        },
      ),
    );
  }

  void showProjectDetails(AppState appState, Project project) {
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
                project.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColor.primary,
                ),
              ),
              const SizedBox(height: 12),
              if (project.description?.trim().isNotEmpty == true) ...[
                Text(project.description!),
                const SizedBox(height: 8),
              ],
              Text('Created: ${AppFormatters.ordinalDate(project.createdAt)}'),
              const SizedBox(height: 8),
              Text('Status: ${project.statusLabel}'),
              if (appState.canWrite) ...[
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: ['Active', 'Closed', 'Archived'].map((statusLabel) {
                    final isCurrent = project.statusLabel == statusLabel;
                    return ChoiceChip(
                      label: Text(statusLabel),
                      selected: isCurrent,
                      selectedColor: AppColor.primary,
                      labelStyle: TextStyle(
                        color: isCurrent ? Colors.white : AppColor.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) async {
                        Navigator.pop(sheetContext);
                        if (isCurrent) return;
                        try {
                          await appState.updateProjectStatus(
                            project.id,
                            statusLabel,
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
                    );
                  }).toList(),
                ),
              ],
              if (appState.canManageMembers) ...[
                const SizedBox(height: 20),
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
                          title: const Text('Delete Project?'),
                          content: Text(
                            'Are you sure you want to delete "${project.name}"? '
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
                        await appState.deleteProject(project.id);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Project deleted.')),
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
                      'Delete Project',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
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
    final filteredProjects = _filtered(appState.projects);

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
                logoIcon: Icons.business,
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
            // SEARCH, FILTER & ADD PROJECT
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
                        hintText: 'Search Projects',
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
                  icon: Icons.create_new_folder_outlined,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CreateProjectScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 18),

            // PROJECT LIST
            Expanded(
              child: RefreshIndicator(
                color: AppColor.primary,
                onRefresh: appState.refreshBusinessData,
                child:
                    appState.isLoadingBusinessData && filteredProjects.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: const EdgeInsets.only(bottom: 20),
                        children: const [
                          SkeletonLoading(
                            child: Column(
                              children: [
                                ListCardSkeleton(showChevron: true),
                                SizedBox(height: 18),
                                ListCardSkeleton(showChevron: true),
                                SizedBox(height: 18),
                                ListCardSkeleton(showChevron: true),
                              ],
                            ),
                          ),
                        ],
                      )
                    : filteredProjects.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 120),
                          Center(
                            child: Text(
                              'No projects found',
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
                        itemCount: filteredProjects.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 18),
                        itemBuilder: (context, index) {
                          final project = filteredProjects[index];
                          return ProjectCard(
                            project: {
                              'name': project.name,
                              'startDate': project.statusLabel,
                              'endDate': AppFormatters.ordinalDate(
                                project.createdAt,
                              ),
                              'status': project.statusLabel,
                              'isArchived': project.isArchived,
                              'icon': _iconForStatus(project.status),
                            },
                            onTap: () => showProjectDetails(appState, project),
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

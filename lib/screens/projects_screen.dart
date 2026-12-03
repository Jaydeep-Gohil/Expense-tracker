import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../widgets/custom_header.dart';
import '../widgets/project_card.dart';
import '../widgets/project_filter_sheet.dart';

class ProjectsScreen extends StatefulWidget {
  final String? businessName;
  final List<String>? businesses;
  final ValueChanged<String>? onBusinessChanged;
  final VoidCallback? onMenuTap;

  const ProjectsScreen({
    super.key,
    this.businessName,
    this.businesses,
    this.onBusinessChanged,
    this.onMenuTap,
  });

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  static const List<String> _defaultBusinesses = [
    'Sylvorn Labs',
    'Sylvorn Tech',
    'Sylvorn Global',
  ];

  final TextEditingController searchController = TextEditingController();
  final TextEditingController projectNameController = TextEditingController();

  String _selectedBusiness = 'Sylvorn Labs';
  DateTimeRange? selectedDateRange;
  String selectedStatus = 'All';
  String selectedArchive = 'All';

  final List<Map<String, dynamic>> projects = [
    {
      'name': 'Padmshakti - Website',
      'startDate': '10th Jan 2026',
      'endDate': '18th Apr 2026',
      'startDateTime': DateTime(2026, 1, 10),
      'endDateTime': DateTime(2026, 4, 18),
      'status': 'Completed',
      'isArchived': false,
      'icon': Icons.check_circle_outline,
    },
    {
      'name': 'Sylvorn Labs - Website',
      'startDate': '18th Apr 2026',
      'endDate': '09th Nov 2026',
      'startDateTime': DateTime(2026, 4, 18),
      'endDateTime': DateTime(2026, 11, 9),
      'status': 'On Hold',
      'isArchived': false,
      'icon': Icons.pause_circle_outline,
    },
    {
      'name': 'Soulful Tone - Mobile Application',
      'startDate': '01st Jun 2026',
      'endDate': '20th Dec 2026',
      'startDateTime': DateTime(2026, 6, 1),
      'endDateTime': DateTime(2026, 12, 20),
      'status': 'Active',
      'isArchived': false,
      'icon': Icons.download_outlined,
    },
    {
      'name': 'Voops - Mobile Application',
      'startDate': '15th Aug 2026',
      'endDate': '30th Nov 2026',
      'startDateTime': DateTime(2026, 8, 15),
      'endDateTime': DateTime(2026, 11, 30),
      'status': 'Active',
      'isArchived': false,
      'icon': Icons.access_time,
    },
    {
      'name': 'Legacy Portal - Web App',
      'startDate': '01st Mar 2025',
      'endDate': '15th Oct 2025',
      'startDateTime': DateTime(2025, 3, 1),
      'endDateTime': DateTime(2025, 10, 15),
      'status': 'Completed',
      'isArchived': true,
      'icon': Icons.archive_outlined,
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    projectNameController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredProjects {
    final query = searchController.text.toLowerCase();

    return projects.where((project) {
      final matchesSearch =
          project['name'].toString().toLowerCase().contains(query);
      final matchesStatus =
          selectedStatus == 'All' || project['status'] == selectedStatus;

      final isArchived = project['isArchived'] == true;
      final matchesArchive = selectedArchive == 'All' ||
          (selectedArchive == 'Archived' && isArchived) ||
          (selectedArchive == 'Active' && !isArchived);

      bool matchesDate = true;
      if (selectedDateRange != null) {
        final start = project['startDateTime'] as DateTime;
        final end = (project['endDateTime'] as DateTime?) ?? start;
        matchesDate = !end.isBefore(selectedDateRange!.start) &&
            !start.isAfter(selectedDateRange!.end);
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

  void showAddProjectDialog() {
    projectNameController.clear();
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text(
            'Add New Project',
            style: TextStyle(
              color: AppColor.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: TextField(
            controller: projectNameController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Enter project name',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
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
                final name = projectNameController.text.trim();
                if (name.isEmpty) return;
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);
                setState(() {
                  projects.insert(0, {
                    'name': name,
                    'startDate': '${today.day}/${today.month}/${today.year}',
                    'endDate': 'Not set',
                    'startDateTime': today,
                    'endDateTime': null,
                    'status': 'Active',
                    'isArchived': false,
                    'icon': Icons.folder_outlined,
                  });
                });
                Navigator.pop(dialogContext);
              },
              child: const Text('Add Project'),
            ),
          ],
        );
      },
    );
  }

  void showProjectDetails(Map<String, dynamic> project) {
    final isArchived = project['isArchived'] == true;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                project['name'],
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColor.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text('Start Date: ${project['startDate']}'),
              const SizedBox(height: 8),
              Text('End Date: ${project['endDate']}'),
              const SizedBox(height: 8),
              Text('Status: ${project['status']}'),
              const SizedBox(height: 8),
              Text('State: ${isArchived ? 'Archived' : 'Active'}'),
              const SizedBox(height: 20),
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
                logoIcon: Icons.business,
                businesses: availableBusinesses,
                onBusinessChanged: (value) {
                  if (widget.onBusinessChanged != null) {
                    widget.onBusinessChanged!(value);
                  } else {
                    setState(() => _selectedBusiness = value);
                  }
                },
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
                  onTap: showAddProjectDialog,
                ),
              ],
            ),

            const SizedBox(height: 18),

            // PROJECT LIST
            Expanded(
              child: filteredProjects.isEmpty
                  ? const Center(
                      child: Text(
                        'No projects found',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 20),
                      itemCount: filteredProjects.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 18),
                      itemBuilder: (context, index) {
                        final project = filteredProjects[index];
                        return ProjectCard(
                          project: project,
                          onTap: () => showProjectDetails(project),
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

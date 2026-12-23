import 'package:flutter/material.dart';

import '../constants/color.dart';

class ProjectFilterSheet extends StatefulWidget {
  final DateTimeRange? initialDateRange;
  final String initialStatus;
  final String initialArchive;
  final void Function(DateTimeRange? dateRange, String status, String archive)
      onApply;

  const ProjectFilterSheet({
    super.key,
    required this.initialDateRange,
    required this.initialStatus,
    required this.initialArchive,
    required this.onApply,
  });

  @override
  State<ProjectFilterSheet> createState() => _ProjectFilterSheetState();
}

class _ProjectFilterSheetState extends State<ProjectFilterSheet> {
  final List<String> statusList = ['All', 'Active', 'Completed', 'On Hold'];
  final List<String> archiveList = ['All', 'Active', 'Archived'];

  late DateTimeRange? dateRange;
  late String selectedStatus;
  late String selectedArchive;

  @override
  void initState() {
    super.initState();
    dateRange = widget.initialDateRange;
    selectedStatus = widget.initialStatus;
    selectedArchive = widget.initialArchive;
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: dateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: BrandColor.brand1,
              onPrimary: Colors.white,
              onSurface: BrandColor.brand1,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => dateRange = picked);
    }
  }

  Widget _buildChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColor.primary : const Color(0xFFF8F7F2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColor.primary : Gray_palette.gray4,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColor.primary,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Filter Projects',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColor.primary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      dateRange = null;
                      selectedStatus = 'All';
                      selectedArchive = 'All';
                    });
                  },
                  child: const Text(
                    'Reset',
                    style: TextStyle(
                      color: BrandColor.brand4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 1. DATE RANGE PICKER
            const Text(
              'Date Range',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColor.primary,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _selectDateRange,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F7F2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: dateRange != null
                        ? AppColor.primary
                        : Gray_palette.gray4,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.date_range_outlined,
                      color: AppColor.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        dateRange == null
                            ? 'Select date range'
                            : '${_formatDate(dateRange!.start)} - ${_formatDate(dateRange!.end)}',
                        style: TextStyle(
                          fontSize: 14,
                          color: dateRange != null
                              ? AppColor.primary
                              : Gray_palette.gray7,
                        ),
                      ),
                    ),
                    if (dateRange != null)
                      GestureDetector(
                        onTap: () => setState(() => dateRange = null),
                        child: const Icon(
                          Icons.close,
                          size: 18,
                          color: Gray_palette.gray7,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 2. PROJECT STATUS
            const Text(
              'Project Status',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColor.primary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: statusList.map((status) {
                return _buildChip(
                  label: status,
                  isSelected: selectedStatus == status,
                  onTap: () => setState(() => selectedStatus = status),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // 3. ARCHIVED / ACTIVE
            const Text(
              'Archived / Active',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColor.primary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: archiveList.map((option) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: option == archiveList.last ? 0 : 8,
                    ),
                    child: _buildChip(
                      label: option,
                      isSelected: selectedArchive == option,
                      onTap: () => setState(() => selectedArchive = option),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // APPLY BUTTON
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                onPressed: () {
                  widget.onApply(dateRange, selectedStatus, selectedArchive);
                  Navigator.pop(context);
                },
                child: const Text(
                  'Apply Filters',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

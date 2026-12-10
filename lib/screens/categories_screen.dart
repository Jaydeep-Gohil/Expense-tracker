import 'package:flutter/material.dart';

import '../constants/color.dart';
import 'create_category_screen.dart';
import '../widgets/category_card.dart';
import '../widgets/category_filter_sheet.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final TextEditingController searchController = TextEditingController();

  DateTimeRange? selectedDateRange;
  String selectedKind = 'All';
  String selectedArchive = 'All';

  final List<Map<String, dynamic>> categories = [
    {
      'name': 'Internships',
      'kind': 'Income',
      'color': const Color(0xFF39599D),
      'createdAt': DateTime(2026, 1, 10),
      'isArchived': false,
      'icon': Icons.category_outlined,
    },
    {
      'name': 'Office Supplies',
      'kind': 'Expense',
      'color': const Color(0xFF39599D),
      'createdAt': DateTime(2026, 2, 14),
      'isArchived': false,
      'icon': Icons.category_outlined,
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredCategories {
    final query = searchController.text.trim().toLowerCase();

    return categories.where((category) {
      final matchesSearch =
          category['name'].toString().toLowerCase().contains(query) ||
              category['kind'].toString().toLowerCase().contains(query);
      final matchesKind =
          selectedKind == 'All' || category['kind'] == selectedKind;

      final isArchived = category['isArchived'] == true;
      final matchesArchive = selectedArchive == 'All' ||
          (selectedArchive == 'Archived' && isArchived) ||
          (selectedArchive == 'Active' && !isArchived);

      bool matchesDate = true;
      if (selectedDateRange != null) {
        final created = category['createdAt'] as DateTime;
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
      builder: (_) => CategoryFilterSheet(
        initialDateRange: selectedDateRange,
        initialKind: selectedKind,
        initialArchive: selectedArchive,
        onApply: (dateRange, kind, archive) {
          setState(() {
            selectedDateRange = dateRange;
            selectedKind = kind;
            selectedArchive = archive;
          });
        },
      ),
    );
  }

  void showCategoryDetails(Map<String, dynamic> category) {
    final isArchived = category['isArchived'] == true;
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
                category['name'] as String,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColor.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text('Kind: ${category['kind']}'),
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
                      category['isArchived'] = !isArchived;
                    });
                    Navigator.pop(sheetContext);
                  },
                  child: Text(
                    isArchived ? 'Unarchive Category' : 'Archive Category',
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
              // SEARCH, FILTER & ADD CATEGORY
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
                          hintText: 'Search Categories',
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
                    icon: Icons.new_label_outlined,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CreateCategoryScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // CATEGORIES LIST
              Expanded(
                child: filteredCategories.isEmpty
                    ? const Center(
                        child: Text(
                          'No categories found',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 20),
                        itemCount: filteredCategories.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 18),
                        itemBuilder: (context, index) {
                          final category = filteredCategories[index];
                          return CategoryCard(
                            category: category,
                            onTap: () => showCategoryDetails(category),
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

import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../models/category.dart';
import '../providers/app_state.dart';
import '../services/supabase_service.dart';
import '../widgets/category_card.dart';
import '../widgets/category_filter_sheet.dart';
import 'create_category_screen.dart';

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

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<CategoryItem> _filtered(List<CategoryItem> categories) {
    final query = searchController.text.trim().toLowerCase();

    return categories.where((category) {
      final matchesSearch = category.name.toLowerCase().contains(query) ||
          category.kindLabel.toLowerCase().contains(query);
      final matchesKind =
          selectedKind == 'All' || category.kindLabel == selectedKind;

      bool matchesDate = true;
      if (selectedDateRange != null) {
        final created = category.createdAt;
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

      // Categories table only exposes non-deleted rows (soft-deleted via deleted_at).
      final matchesArchive =
          selectedArchive == 'All' || selectedArchive == 'Active';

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

  void showCategoryDetails(AppState appState, CategoryItem category) {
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
              Row(
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: category.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      category.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColor.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Kind: ${category.kindLabel}'),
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
                        await appState.deleteCategory(category.id);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Category deleted.')),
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
                      'Delete Category',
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
    final filteredCategories = _filtered(appState.categories);

    return Scaffold(
      backgroundColor: AppColor.primary,
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Categories',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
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
                child: RefreshIndicator(
                  color: AppColor.primary,
                  onRefresh: appState.refreshBusinessData,
                  child: filteredCategories.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 120),
                            Center(
                              child: Text(
                                'No categories found',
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
                          itemCount: filteredCategories.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 18),
                          itemBuilder: (context, index) {
                            final category = filteredCategories[index];
                            return CategoryCard(
                              category: {
                                'name': category.name,
                                'kind': category.kindLabel,
                                'color': category.color,
                                'createdAt': category.createdAt,
                                'icon': Icons.category_outlined,
                              },
                              onTap: () =>
                                  showCategoryDetails(appState, category),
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

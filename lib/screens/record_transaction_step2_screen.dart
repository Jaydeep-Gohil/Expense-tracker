import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../providers/app_state.dart';
import '../services/supabase_service.dart';
import '../widgets/account_card.dart';
import '../widgets/back_record_button_bar.dart';
import '../widgets/labeled_dropdown_field.dart';
import 'add_account_screen.dart';
import 'create_category_screen.dart';
import 'create_party_screen.dart';
import 'create_project_screen.dart';
import '../widgets/fixed_form_scaffold.dart';

class RecordTransactionStep2Screen extends StatefulWidget {
  final bool isIncome;
  final double amount;
  final DateTime occurredOn;
  final String description;

  const RecordTransactionStep2Screen({
    super.key,
    required this.isIncome,
    required this.amount,
    required this.occurredOn,
    required this.description,
  });

  @override
  State<RecordTransactionStep2Screen> createState() =>
      _RecordTransactionStep2ScreenState();
}

class _RecordTransactionStep2ScreenState
    extends State<RecordTransactionStep2Screen> {
  final _formKey = GlobalKey<FormState>();

  String? selectedAccountId;
  String selectedPartyId = 'none';
  String selectedProjectId = 'none';
  String selectedCategoryId = 'none';
  bool isSaving = false;

  Future<void> _createParty() async {
    final beforeIds = AppScope.read(context).parties.map((p) => p.id).toSet();
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreatePartyScreen()),
    );
    if (!mounted) return;
    final created = AppScope.read(
      context,
    ).parties.where((p) => !beforeIds.contains(p.id)).toList();
    if (created.isNotEmpty) {
      setState(() => selectedPartyId = created.first.id);
    }
  }

  Future<void> _createProject() async {
    final beforeIds = AppScope.read(context).projects.map((p) => p.id).toSet();
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateProjectScreen()),
    );
    if (!mounted) return;
    final created = AppScope.read(
      context,
    ).projects.where((p) => !beforeIds.contains(p.id)).toList();
    if (created.isNotEmpty) {
      setState(() => selectedProjectId = created.first.id);
    }
  }

  Future<void> _createCategory() async {
    final beforeIds = AppScope.read(
      context,
    ).categories.map((c) => c.id).toSet();
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateCategoryScreen()),
    );
    if (!mounted) return;
    final created = AppScope.read(context).categories
        .where(
          (c) =>
              !beforeIds.contains(c.id) &&
              (c.kind == 'both' ||
                  (widget.isIncome ? c.kind == 'income' : c.kind == 'expense')),
        )
        .toList();
    if (created.isNotEmpty) {
      setState(() => selectedCategoryId = created.first.id);
    }
  }

  Future<void> submitTransaction(AppState appState) async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final accountId = selectedAccountId;
    if (accountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please create an account first.')),
      );
      return;
    }

    setState(() => isSaving = true);
    try {
      await appState.createTransaction(
        isIncome: widget.isIncome,
        amount: widget.amount,
        occurredOn: widget.occurredOn,
        description: widget.description,
        accountId: accountId,
        partyId: selectedPartyId == 'none' ? null : selectedPartyId,
        projectId: selectedProjectId == 'none' ? null : selectedProjectId,
        categoryId: selectedCategoryId == 'none' ? null : selectedCategoryId,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaction saved successfully!')),
      );
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(SupabaseService.formatError(e))));
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final activeAccounts = appState.accounts
        .where((a) => !a.isArchived)
        .toList();
    final parties = appState.parties;
    final projects = appState.projects.where((p) => !p.isArchived).toList();
    final categories = appState.categories.where((c) {
      if (c.kind == 'both') return true;
      return widget.isIncome ? c.kind == 'income' : c.kind == 'expense';
    }).toList();

    if (activeAccounts.isNotEmpty &&
        (selectedAccountId == null ||
            !activeAccounts.any((a) => a.id == selectedAccountId))) {
      selectedAccountId = activeAccounts.first.id;
    }

    final accountOptions = <String, String>{
      for (final a in activeAccounts) a.id: a.name,
    };
    final accountIcons = <String, IconData>{
      for (final a in activeAccounts)
        a.name: AccountCard.iconForKind(a.kindLabel),
    };

    final partyByLabel = <String, String>{'None': 'none'};
    final partyIcons = <String, IconData>{'None': Icons.person_outline};
    for (final p in parties) {
      final label = partyByLabel.containsKey(p.name)
          ? '${p.name} (${p.typeLabel})'
          : p.name;
      partyByLabel[label] = p.id;
      partyIcons[label] = p.type == 'company'
          ? Icons.business_outlined
          : Icons.person_outline;
    }

    final projectByLabel = <String, String>{'None': 'none'};
    final projectIcons = <String, IconData>{'None': Icons.folder_open_outlined};
    for (final p in projects) {
      projectByLabel[p.name] = p.id;
      projectIcons[p.name] = Icons.folder_open_outlined;
    }

    final categoryByLabel = <String, String>{'None': 'none'};
    final categoryIcons = <String, IconData>{'None': Icons.category_outlined};
    for (final c in categories) {
      categoryByLabel[c.name] = c.id;
      categoryIcons[c.name] = Icons.category_outlined;
    }

    String labelForId(Map<String, String> map, String id, String fallback) {
      for (final entry in map.entries) {
        if (entry.value == id) return entry.key;
      }
      return fallback;
    }

    final selectedAccountLabel = selectedAccountId != null
        ? (accountOptions[selectedAccountId] ??
              (activeAccounts.isNotEmpty ? activeAccounts.first.name : ''))
        : '';

    return FixedFormScaffold(
      backgroundColor: Colors.white,
      referenceHeight: 720,
      form: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              // BACK BUTTON
              GestureDetector(
                onTap: () => Navigator.maybePop(context),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.chevron_left,
                      color: BrandColor.brand1,
                      size: 22,
                    ),
                    SizedBox(width: 2),
                    Text(
                      'Back',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: BrandColor.brand1,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 2),

              // TITLE
              const Text(
                'Record Transaction',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: BrandColor.brand1,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(height: 6),

              // SUBTITLE
              const Text(
                'Add a new transaction to your records.',
                style: TextStyle(fontSize: 14, color: Gray_palette.gray7),
              ),

              const Spacer(flex: 3),

              if (activeAccounts.isEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Gray_palette.gray1,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Gray_palette.gray4),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'No active accounts yet',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: BrandColor.brand1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Create a bank, cash, card, or wallet account before recording transactions.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Gray_palette.gray10,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddAccountScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BrandColor.brand1,
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Account'),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // ACCOUNT DROPDOWN
                LabeledDropdownField(
                  label: widget.isIncome
                      ? 'Received In Account'
                      : 'Paid From Account',
                  isRequired: true,
                  value: selectedAccountLabel,
                  options: accountIcons,
                  onChanged: (value) {
                    final match = activeAccounts.firstWhere(
                      (a) => a.name == value,
                    );
                    setState(() => selectedAccountId = match.id);
                  },
                ),
              ],

              const SizedBox(height: 16),

              // PARTY DROPDOWN
              LabeledDropdownField(
                label: widget.isIncome ? 'From Party' : 'To Party',
                value: labelForId(partyByLabel, selectedPartyId, 'None'),
                options: partyIcons,
                onChanged: (value) => setState(
                  () => selectedPartyId = partyByLabel[value] ?? 'none',
                ),
                createLabel: appState.canWrite ? 'Create Party' : null,
                onCreate: appState.canWrite ? _createParty : null,
              ),

              const SizedBox(height: 16),

              // PROJECT DROPDOWN
              LabeledDropdownField(
                label: 'Project',
                value: labelForId(projectByLabel, selectedProjectId, 'None'),
                options: projectIcons,
                onChanged: (value) => setState(
                  () => selectedProjectId = projectByLabel[value] ?? 'none',
                ),
                createLabel: appState.canWrite ? 'Create Project' : null,
                onCreate: appState.canWrite ? _createProject : null,
              ),

              const SizedBox(height: 16),

              // CATEGORY DROPDOWN
              LabeledDropdownField(
                label: 'Category',
                value: labelForId(categoryByLabel, selectedCategoryId, 'None'),
                options: categoryIcons,
                onChanged: (value) => setState(
                  () => selectedCategoryId = categoryByLabel[value] ?? 'none',
                ),
                createLabel: appState.canWrite ? 'Create Category' : null,
                onCreate: appState.canWrite ? _createCategory : null,
              ),

              const Spacer(flex: 4),

              // BACK & RECORD BUTTONS
              BackRecordButtonBar(
                isLoading: isSaving,
                onBack: () => Navigator.maybePop(context),
                onRecord: () {
                  if (!isSaving) submitTransaction(appState);
                },
              ),

              const Spacer(flex: 1),
            ],
          ),
        ),
      ),
    );
  }
}

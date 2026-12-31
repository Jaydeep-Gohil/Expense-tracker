import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../providers/app_state.dart';
import '../services/supabase_service.dart';
import '../widgets/custom_dropdown_field.dart';
import '../widgets/custome_text_field.dart';
import '../widgets/field_label.dart';

class BusinessSettingsScreen extends StatefulWidget {
  const BusinessSettingsScreen({super.key});

  @override
  State<BusinessSettingsScreen> createState() => _BusinessSettingsScreenState();
}

class _BusinessSettingsScreenState extends State<BusinessSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  String selectedCurrency = 'INR';
  bool _initialized = false;
  bool isSaving = false;

  static const List<Map<String, String>> currencyList = [
    {'code': 'INR', 'symbol': '₹'},
    {'code': 'USD', 'symbol': '\$'},
    {'code': 'EUR', 'symbol': '€'},
    {'code': 'GBP', 'symbol': '£'},
  ];

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final biz = AppScope.read(context).selectedBusiness;
      if (biz != null) {
        nameController.text = biz.name;
        selectedCurrency =
            currencyList.any((c) => c['code'] == biz.currencyCode)
            ? biz.currencyCode
            : 'INR';
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);
    try {
      await AppScope.read(context).updateCurrentBusiness(
        name: nameController.text.trim(),
        currencyCode: selectedCurrency,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Business updated successfully!')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(SupabaseService.formatError(e))));
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Business'),
        content: const Text(
          'This will hide the business and its records from all members. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: BrandColor.brand11),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => isSaving = true);
    try {
      await AppScope.read(context).deleteCurrentBusiness();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Business deleted.')));
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(SupabaseService.formatError(e))));
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final canEdit = appState.canManageMembers;
    final canDelete = appState.isOwner;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text(
          'Business Settings',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: BrandColor.brand1,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: BrandColor.brand1),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            24 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FieldLabel(text: 'Business Name', isRequired: true),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: nameController,
                  hintText: 'Sylvorn Labs',
                  prefixIcon: Icons.domain_outlined,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter business name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                const FieldLabel(text: 'Currency', isRequired: true),
                const SizedBox(height: 8),
                CustomDropdownField<String>(
                  value: selectedCurrency,
                  prefixWidget: Text(
                    currencyList.firstWhere(
                      (c) => c['code'] == selectedCurrency,
                    )['symbol']!,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: BrandColor.brand1,
                    ),
                  ),
                  items: currencyList
                      .map(
                        (currency) => DropdownMenuItem<String>(
                          value: currency['code'],
                          child: Text(currency['code']!),
                        ),
                      )
                      .toList(),
                  onChanged: canEdit
                      ? (value) {
                          if (value != null) {
                            setState(() => selectedCurrency = value);
                          }
                        }
                      : (_) {},
                ),
                const SizedBox(height: 12),
                Text(
                  'Your role: ${appState.currentMembership?.roleLabel ?? 'Member'}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Gray_palette.gray10,
                  ),
                ),
                const SizedBox(height: 32),
                if (canEdit)
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : _saveChanges,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BrandColor.brand1,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        elevation: 0,
                      ),
                      child: isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Save Changes',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                if (canDelete) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: isSaving ? null : _confirmDelete,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: BrandColor.brand11,
                        side: const BorderSide(color: BrandColor.brand11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      icon: const Icon(Icons.delete_outline, size: 20),
                      label: const Text(
                        'Delete Business',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

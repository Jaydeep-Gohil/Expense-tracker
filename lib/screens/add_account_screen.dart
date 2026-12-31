import 'package:expense_tracker/constants/color.dart';
import 'package:expense_tracker/providers/app_state.dart';
import 'package:expense_tracker/services/supabase_service.dart';
import 'package:expense_tracker/widgets/field_label.dart';
import 'package:flutter/material.dart';

import '../widgets/custom_dropdown_field.dart';
import '../widgets/custome_text_field.dart';
import '../widgets/fixed_form_scaffold.dart';

class AddAccountScreen extends StatefulWidget {
  const AddAccountScreen({super.key});

  @override
  State<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends State<AddAccountScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController balanceController = TextEditingController();

  String selectedCurrency = 'Cash';
  bool isLoading = false;

  final List<Map<String, String>> currencyList = [
    {'code': 'Cash', 'symbol': '💵'},
    {'code': 'Bank', 'symbol': '🏦'},
    {'code': 'Card', 'symbol': '💳'},
    {'code': 'Wallet', 'symbol': '👛'},
    {'code': 'Other', 'symbol': '📁'},
  ];

  Future<void> addAccount() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final cleaned = balanceController.text.trim().replaceAll(',', '');
    final openingBalance = double.parse(cleaned);
    if (openingBalance < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Opening balance cannot be negative.')),
      );
      return;
    }

    setState(() => isLoading = true);
    try {
      await AppScope.read(context).createAccount(
        name: nameController.text.trim(),
        kind: selectedCurrency,
        openingBalance: openingBalance,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account added successfully!')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(SupabaseService.formatError(e))));
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    balanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FixedFormScaffold(
      backgroundColor: Colors.white,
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
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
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

              const Spacer(flex: 3),

              // TITLE
              const Text(
                'Add Account',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: BrandColor.brand1,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(height: 10),

              // SUBTITLE
              const Text(
                'Add bank or wallet account to track transactions.',
                style: TextStyle(fontSize: 14, color: Gray_palette.gray7),
              ),

              const Spacer(flex: 2),

              // BANK NAME
              FieldLabel(text: 'Name', isRequired: true),

              const SizedBox(height: 8),
              CustomTextField(
                controller: nameController,
                hintText: 'HDFC Bank',
                prefixIcon: Icons.domain_outlined,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter Bank name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 22),

              // DROPDOWN
              FieldLabel(text: 'Kind', isRequired: true),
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
                items: currencyList.map((currency) {
                  return DropdownMenuItem<String>(
                    value: currency['code'],
                    child: Text(currency['code']!),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedCurrency = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 22),

              FieldLabel(text: 'Opening Balance', isRequired: true),

              const SizedBox(height: 8),
              CustomTextField(
                keyboardType: TextInputType.number,
                controller: balanceController,
                hintText: '10,000 INR',
                prefixIcon: Icons.currency_rupee,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter Balance';
                  }
                  final cleaned = value.trim().replaceAll(',', '');
                  if (double.tryParse(cleaned) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),

              const Spacer(flex: 2),

              // ADD Account BUTTON
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : addAccount,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BrandColor.brand1,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 0,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Add Account',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              const Spacer(flex: 1),
            ],
          ),
        ),
      ),
    );
  }
}

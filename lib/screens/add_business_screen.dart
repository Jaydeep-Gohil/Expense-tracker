import 'package:expense_tracker/constants/color.dart';
import 'package:expense_tracker/providers/app_state.dart';
import 'package:expense_tracker/services/supabase_service.dart';
import 'package:expense_tracker/widgets/field_label.dart';
import 'package:flutter/material.dart';

import '../widgets/custom_dropdown_field.dart';
import '../widgets/custome_text_field.dart';
import '../widgets/fixed_form_scaffold.dart';

class AddBusinessScreen extends StatefulWidget {
  final bool isOnboarding;

  const AddBusinessScreen({super.key, this.isOnboarding = false});

  @override
  State<AddBusinessScreen> createState() => _AddBusinessScreenState();
}

class _AddBusinessScreenState extends State<AddBusinessScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  String selectedCurrency = 'INR';
  bool isLoading = false;

  final List<Map<String, String>> currencyList = [
    {'code': 'INR', 'symbol': '₹'},
    {'code': 'USD', 'symbol': '\$'},
    {'code': 'EUR', 'symbol': '€'},
    {'code': 'GBP', 'symbol': '£'},
  ];

  Future<void> addBusiness() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => isLoading = true);
    try {
      await AppScope.read(context).createBusiness(
        name: nameController.text.trim(),
        currencyCode: selectedCurrency,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Business added successfully!')),
      );
      if (!widget.isOnboarding) {
        Navigator.maybePop(context);
      }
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

              // BACK / SIGN OUT BUTTON
              if (!widget.isOnboarding)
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
                )
              else
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => AppScope.read(context).signOut(),
                    icon: const Icon(Icons.logout, size: 18),
                    label: const Text('Sign Out'),
                    style: TextButton.styleFrom(
                      foregroundColor: BrandColor.brand1,
                    ),
                  ),
                ),

              const Spacer(flex: 3),

              // TITLE
              const Text(
                'Add Business',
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
                'Set up your business details to get started.',
                style: TextStyle(fontSize: 14, color: Gray_palette.gray7),
              ),

              const Spacer(flex: 2),

              // BUSINESS NAME
              FieldLabel(text: 'Name', isRequired: true),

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
              const SizedBox(height: 22),

              // DROPDOWN
              FieldLabel(text: 'Currency', isRequired: true),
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

              const Spacer(flex: 2),

              // ADD BUSINESS BUTTON
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : addBusiness,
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
                          'Add Business',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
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

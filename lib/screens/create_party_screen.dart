import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../providers/app_state.dart';
import '../services/supabase_service.dart';
import '../widgets/custom_dropdown_field.dart';
import '../widgets/custome_text_field.dart';
import '../widgets/field_label.dart';
import '../widgets/fixed_form_scaffold.dart';

class CreatePartyScreen extends StatefulWidget {
  const CreatePartyScreen({super.key});

  @override
  State<CreatePartyScreen> createState() => _CreatePartyScreenState();
}

class _CreatePartyScreenState extends State<CreatePartyScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  // Matches Supabase parties.type CHECK constraint ('person' | 'company').
  String selectedKind = 'Person';
  bool isLoading = false;

  final List<Map<String, String>> kindList = [
    {'code': 'Person', 'symbol': '👤'},
    {'code': 'Company', 'symbol': '🏢'},
  ];

  Future<void> createParty() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => isLoading = true);
    try {
      await AppScope.read(context).createParty(
        type: selectedKind,
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
        notes: notesController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Party created successfully!')),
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
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    notesController.dispose();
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

              const Spacer(flex: 2),

              // TITLE & SUBTITLE
              const Text(
                'Create Party',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: BrandColor.brand1,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Add a person or business you deal with.',
                style: TextStyle(fontSize: 14, color: Gray_palette.gray7),
              ),

              const Spacer(flex: 1),

              // ROW 1: NAME & KIND
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel(text: 'Name', isRequired: true),
                        const SizedBox(height: 8),
                        CustomTextField(
                          controller: nameController,
                          hintText: 'Shree Laxman',
                          prefixIcon: Icons.wallet_outlined,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter name';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel(text: 'Kind', isRequired: true),
                        const SizedBox(height: 8),
                        CustomDropdownField<String>(
                          value: selectedKind,
                          prefixWidget: Text(
                            kindList.firstWhere(
                              (k) => k['code'] == selectedKind,
                              orElse: () => {'code': 'Person', 'symbol': '👤'},
                            )['symbol']!,
                            style: const TextStyle(fontSize: 14),
                          ),
                          items: kindList.map((kind) {
                            return DropdownMenuItem<String>(
                              value: kind['code'],
                              child: Text(
                                kind['code']!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                selectedKind = value;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // ROW 2: EMAIL & PHONE
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel(text: 'Email', isRequired: false),
                        const SizedBox(height: 8),
                        CustomTextField(
                          controller: emailController,
                          hintText: 'shree.laxman@exar',
                          prefixIcon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FieldLabel(text: 'Phone', isRequired: false),
                        const SizedBox(height: 8),
                        CustomTextField(
                          controller: phoneController,
                          hintText: '123-456-7890',
                          prefixIcon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // ADDRESS FIELD
              const FieldLabel(text: 'Address', isRequired: false),
              const SizedBox(height: 8),
              CustomTextField(
                controller: addressController,
                hintText: 'Rajkot, Gujarat, India - 360002',
                prefixIcon: Icons.location_on_outlined,
              ),

              const SizedBox(height: 18),

              // NOTES FIELD
              const FieldLabel(text: 'Notes', isRequired: false),
              const SizedBox(height: 8),
              CustomTextField(
                controller: notesController,
                hintText: 'Brothers',
                prefixIcon: Icons.article_outlined,
              ),

              const Spacer(flex: 1),

              // CREATE PARTY BUTTON
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : createParty,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BrandColor.brand1,
                    foregroundColor: Gray_palette.gray1,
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
                          'Create Party',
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

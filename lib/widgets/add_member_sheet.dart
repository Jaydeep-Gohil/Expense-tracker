import 'package:flutter/material.dart';

import '../constants/color.dart';
import 'custome_text_field.dart';
import 'field_label.dart';

class AddMemberResult {
  final String email;
  final String role;

  const AddMemberResult({required this.email, required this.role});
}

class _RoleOption {
  final String value;
  final String label;
  final String description;
  final IconData icon;

  const _RoleOption({
    required this.value,
    required this.label,
    required this.description,
    required this.icon,
  });
}

/// Polished bottom sheet for inviting a teammate by email.
class AddMemberSheet extends StatefulWidget {
  const AddMemberSheet({super.key});

  static Future<AddMemberResult?> show(BuildContext context) {
    return showModalBottomSheet<AddMemberResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const AddMemberSheet(),
    );
  }

  @override
  State<AddMemberSheet> createState() => _AddMemberSheetState();
}

class _AddMemberSheetState extends State<AddMemberSheet> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String _selectedRole = 'member';

  static const _roles = [
    _RoleOption(
      value: 'admin',
      label: 'Admin',
      description: 'Can manage settings, members and records',
      icon: Icons.admin_panel_settings_outlined,
    ),
    _RoleOption(
      value: 'member',
      label: 'Member',
      description: 'Can create and edit business records',
      icon: Icons.person_outline,
    ),
    _RoleOption(
      value: 'viewer',
      label: 'Viewer',
      description: 'Can view information only',
      icon: Icons.visibility_outlined,
    ),
  ];

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      AddMemberResult(email: _emailController.text.trim(), role: _selectedRole),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Gray_palette.gray4,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: Gray_palette.gray2,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_add_alt_1_outlined,
                      color: BrandColor.brand1,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add Member',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: BrandColor.brand1,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Invite a teammate to this business.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Gray_palette.gray7,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    color: BrandColor.brand1,
                    tooltip: 'Close',
                  ),
                ],
              ),
              const SizedBox(height: 26),
              const FieldLabel(text: 'User Email', isRequired: true),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _emailController,
                hintText: 'teammate@example.com',
                prefixIcon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your email';
                  }
                  final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                  if (!emailRegex.hasMatch(value.trim())) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 22),
              const FieldLabel(text: 'Role', isRequired: true),
              const SizedBox(height: 10),
              ..._roles.map((role) => _buildRoleOption(role)),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: BrandColor.brand1,
                          side: const BorderSide(color: BrandColor.brand1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BrandColor.brand1,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                        ),
                        icon: const Icon(
                          Icons.person_add_alt_1_outlined,
                          size: 19,
                        ),
                        label: const Text(
                          'Add Member',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleOption(_RoleOption role) {
    final selected = _selectedRole == role.value;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => setState(() => _selectedRole = role.value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: selected ? Gray_palette.gray1 : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? BrandColor.brand1 : Gray_palette.gray4,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: selected ? BrandColor.brand1 : Gray_palette.gray2,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  role.icon,
                  size: 21,
                  color: selected ? Colors.white : BrandColor.brand1,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      role.label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: BrandColor.brand1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      role.description,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Gray_palette.gray7,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked,
                size: 22,
                color: selected ? BrandColor.brand7 : Gray_palette.gray5,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:expense_tracker/providers/app_state.dart';
import 'package:expense_tracker/services/supabase_service.dart';
import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../widgets/custom_buttom.dart';
import '../widgets/custome_text_field.dart';
import '../widgets/field_label.dart';
import '../widgets/fixed_form_scaffold.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;

  Future<void> resetPassword() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => isLoading = true);
    try {
      final appState = AppScope.read(context);
      final wasRecovery = appState.isPasswordRecovery;
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);

      await appState.auth.updatePassword(passwordController.text);

      if (wasRecovery) {
        await appState.signOut();
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Password reset successfully! Please sign in with your new password.',
            ),
          ),
        );
        navigator.popUntil((route) => route.isFirst);
      } else {
        appState.clearPasswordRecovery();
        if (!mounted) return;
        messenger.showSnackBar(
          const SnackBar(content: Text('Password reset successfully!')),
        );
        navigator.maybePop();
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
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FixedFormScaffold(
      backgroundColor: Gray_palette.gray1,
      form: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //top spacing
              const Spacer(flex: 3),

              // TITLE
              const Text(
                'Reset Password?',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: Gray_palette.gray12,
                  letterSpacing: -0.5,
                ),
              ),

              const SizedBox(height: 8),

              // SUBTITLE
              const Text(
                'Enter your new password below',
                style: TextStyle(fontSize: 14, color: Gray_palette.gray10),
              ),

              const Spacer(flex: 2),

              //PASSWORD FIELD
              const FieldLabel(text: 'Password', isRequired: true),
              const SizedBox(height: 8),
              CustomTextField(
                controller: passwordController,
                hintText: 'Set Strong Password',
                prefixIcon: Icons.vpn_key_outlined,
                obscureText: obscurePassword,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a password';
                  }
                  if (value.length < 8) {
                    return 'Password must be at least 8 characters';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 22),

              // CONFIRM PASSWORD FIELD
              const FieldLabel(text: 'Confirm Password', isRequired: true),
              const SizedBox(height: 8),
              CustomTextField(
                controller: confirmPasswordController,
                hintText: 'Confirm Password',
                prefixIcon: Icons.vpn_key_outlined,
                obscureText: obscureConfirmPassword,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please confirm your password';
                  }
                  if (value != passwordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),

              const Spacer(flex: 2),

              // RESET PASSWORD BUTTON
              CustomButton(
                text: 'Reset Password',
                isLoading: isLoading,
                onPressed: resetPassword,
              ),

              const SizedBox(height: 20),

              // BACK TO LOGIN LINK
              Center(
                child: GestureDetector(
                  onTap: () async {
                    final appState = AppScope.read(context);
                    if (appState.isPasswordRecovery) {
                      await appState.signOut();
                    } else {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    }
                  },
                  child: const Text(
                    'Back To Login',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: BrandColor.brand5,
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

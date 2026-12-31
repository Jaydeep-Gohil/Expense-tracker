import 'package:expense_tracker/providers/app_state.dart';
import 'package:expense_tracker/screens/verify_email_screen.dart';
import 'package:expense_tracker/services/supabase_service.dart';
import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../widgets/custom_buttom.dart';
import '../widgets/custome_text_field.dart';
import '../widgets/field_label.dart';
import '../widgets/fixed_form_scaffold.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool obscurePassword = true;
  bool isLoading = false;

  Future<void> createAccount() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => isLoading = true);
    try {
      final appState = AppScope.read(context);
      final email = emailController.text.trim();
      final response = await appState.auth.signUp(
        fullName: fullNameController.text.trim(),
        email: email,
        password: passwordController.text,
      );
      if (!mounted) return;

      if (response.session != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account created successfully!')),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else if (response.user?.identities?.isEmpty ?? false) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'This email is already registered. Please sign in or resend verification.',
            ),
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => VerifyEmailScreen(email: email),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => VerifyEmailScreen(email: email),
          ),
        );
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
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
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
              const Spacer(flex: 3),

              //  Top spacing
              const SizedBox(height: 24),

              // TITLE
              const Text(
                'Create Account',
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
                'Get started with voops and take control\nof your business finances.',
                style: TextStyle(
                  fontSize: 14,
                  color: Gray_palette.gray9,
                  height: 1.45,
                ),
              ),

              const Spacer(flex: 2),

              // FULL NAME
              const FieldLabel(text: 'Full Name', isRequired: true),
              const SizedBox(height: 8),
              CustomTextField(
                controller: fullNameController,
                hintText: 'Shree Ram',
                prefixIcon: Icons.person_outline,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your full name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 22),

              // EMAIL
              const FieldLabel(text: 'Email', isRequired: true),
              const SizedBox(height: 8),
              CustomTextField(
                controller: emailController,
                hintText: 'shree.ram@example.com',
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

              // PASSWORD
              const FieldLabel(text: 'Password', isRequired: true),
              const SizedBox(height: 8),
              CustomTextField(
                controller: passwordController,
                hintText: 'Strong Password',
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

              const Spacer(flex: 2),

              // CREATE ACCOUNT BUTTON
              CustomButton(
                text: 'Create Account',
                isLoading: isLoading,
                onPressed: createAccount,
              ),

              const SizedBox(height: 20),

              // LOGIN LINK
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    const Text(
                      'Already have an account? ',
                      style: TextStyle(
                        fontSize: 13,
                        color: Gray_palette.gray10,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(
                          context,
                        ).popUntil((route) => route.isFirst);
                      },
                      child: const Text(
                        'Login',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: BrandColor.brand5,
                        ),
                      ),
                    ),
                  ],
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

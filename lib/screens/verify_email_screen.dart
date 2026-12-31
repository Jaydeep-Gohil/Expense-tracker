import 'dart:async';

import 'package:expense_tracker/providers/app_state.dart';
import 'package:expense_tracker/services/supabase_service.dart';
import 'package:flutter/material.dart';
import 'package:open_mail_launcher/open_mail_launcher.dart';

import '../constants/color.dart';
import '../widgets/custom_buttom.dart';
import '../widgets/fixed_form_scaffold.dart';

class VerifyEmailScreen extends StatefulWidget {
  final String email;

  const VerifyEmailScreen({super.key, required this.email});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  Timer? _cooldownTimer;
  int _cooldownSeconds = 0;
  bool _isResending = false;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _startCooldown([int seconds = 60]) {
    _cooldownTimer?.cancel();
    setState(() => _cooldownSeconds = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() => _cooldownSeconds = 0);
      } else {
        setState(() => _cooldownSeconds--);
      }
    });
  }

  Future<void> openEmailApp(BuildContext context) async {
    try {
      await OpenMailLauncher.openMailApp();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open email app.')),
      );
    }
  }

  Future<void> resendEmail(BuildContext context) async {
    if (_isResending || _cooldownSeconds > 0) return;

    setState(() => _isResending = true);
    try {
      await AppScope.read(context).auth.resendVerificationEmail(widget.email);
      if (!context.mounted) return;
      _startCooldown(60);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verification link resent to your email.'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      _startCooldown(60);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(SupabaseService.formatError(e))));
    } finally {
      if (mounted) {
        setState(() => _isResending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final canResend = !_isResending && _cooldownSeconds == 0;

    return FixedFormScaffold(
      backgroundColor: Gray_palette.gray1,
      form: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Top spacing
            const Spacer(flex: 3),

            // TITLE
            const Text(
              'Verify Your Email',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: Gray_palette.gray12,
                letterSpacing: -0.5,
              ),
            ),

            const SizedBox(height: 16),

            // EMAIL
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                text: "We've sent a verification link to\n",
                style: const TextStyle(
                  fontSize: 14,
                  color: Gray_palette.gray10,
                  height: 1.45,
                ),
                children: [
                  TextSpan(
                    text: '${widget.email}.\n',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Gray_palette.gray11,
                    ),
                  ),
                  const TextSpan(
                    text:
                        'Please check your inbox and click\nthe link to continue.',
                  ),
                ],
              ),
            ),

            const Spacer(flex: 2),

            // OPEN EMAIL APP BUTTON
            CustomButton(
              text: 'Open Email App',
              onPressed: () => openEmailApp(context),
            ),

            const SizedBox(height: 20),

            // RESEND EMAIL LINK
            GestureDetector(
              onTap: canResend ? () => resendEmail(context) : null,
              child: Text(
                _isResending
                    ? 'Sending...'
                    : _cooldownSeconds > 0
                    ? 'Resend Email (${_cooldownSeconds}s)'
                    : 'Resend Email',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: canResend ? BrandColor.brand5 : Gray_palette.gray8,
                ),
              ),
            ),

            const SizedBox(height: 14),

            GestureDetector(
              onTap: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text(
                "I've Confirmed • Back To Login",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Gray_palette.gray10,
                ),
              ),
            ),

            const Spacer(flex: 1),
          ],
        ),
      ),
    );
  }
}

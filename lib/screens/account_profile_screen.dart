import 'package:flutter/material.dart';

import '../constants/color.dart';
import '../providers/app_state.dart';
import '../services/supabase_service.dart';
import '../widgets/personal_information_sheet.dart';
import 'reset_password_screen.dart';

class AccountProfileScreen extends StatelessWidget {
  const AccountProfileScreen({super.key});

  Future<void> _editPersonalInformation(
    BuildContext context,
    AppState appState,
  ) async {
    final currentName =
        appState.profile?.fullName ??
        appState.currentUser?.userMetadata?['full_name']?.toString() ??
        '';
    final email = appState.profile?.email ?? appState.currentUser?.email ?? '';

    final name = await PersonalInformationSheet.show(
      context,
      initialName: currentName,
      email: email,
    );
    if (name == null || name.trim().isEmpty || !context.mounted) return;

    try {
      await appState.updateProfileName(name.trim());
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully!')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(SupabaseService.formatError(e))));
    }
  }

  Future<void> _confirmSignOut(BuildContext context, AppState appState) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: BrandColor.brand11),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await appState.signOut();
    if (!context.mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final user = appState.currentUser;
    final fullName = appState.profile?.fullName?.trim().isNotEmpty == true
        ? appState.profile!.fullName!
        : (user?.userMetadata?['full_name']?.toString().trim().isNotEmpty ==
                  true
              ? user!.userMetadata!['full_name'].toString()
              : 'My Profile');
    final email = appState.profile?.email ?? user?.email ?? '';

    return Scaffold(
      backgroundColor: AppColor.primary,
      appBar: AppBar(
        title: const Text(
          'Account / Profile',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColor.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const CircleAvatar(
              radius: 45,
              backgroundColor: Color(0xFF39599D),
              child: Icon(Icons.person_outline, size: 48, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text(
              fullName,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              email.isNotEmpty
                  ? email
                  : 'Manage your personal account details.',
              style: const TextStyle(fontSize: 13, color: Colors.white70),
            ),
            const SizedBox(height: 30),

            _profileOption(
              icon: Icons.person_outline,
              title: 'Personal Information',
              subtitle: fullName,
              onTap: () => _editPersonalInformation(context, appState),
            ),
            const SizedBox(height: 14),
            _profileOption(
              icon: Icons.email_outlined,
              title: 'Email Address',
              subtitle: email,
              onTap: () {},
            ),
            const SizedBox(height: 14),
            _profileOption(
              icon: Icons.lock_outline,
              title: 'Change Password',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ResetPasswordScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            _profileOption(
              icon: Icons.logout,
              title: 'Sign Out',
              onTap: () => _confirmSignOut(context, appState),
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileOption({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F7F2),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFF39599D),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  if (subtitle != null && subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 22, color: AppColor.primary),
          ],
        ),
      ),
    );
  }
}

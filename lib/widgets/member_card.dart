import 'package:flutter/material.dart';

import '../constants/color.dart';

class MemberCard extends StatelessWidget {
  final Map<String, dynamic> member;
  final VoidCallback onTap;

  const MemberCard({
    super.key,
    required this.member,
    required this.onTap,
  });

  static IconData iconForRole(String role) {
    switch (role) {
      case 'Owner':
        return Icons.workspace_premium_outlined;
      case 'Admin':
        return Icons.admin_panel_settings_outlined;
      case 'Member':
        return Icons.account_box_outlined;
      case 'Viewer':
        return Icons.visibility_outlined;
      default:
        return Icons.person_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String email = member['email'] as String;
    final String joinedDate = member['joinedDate'] as String;
    final String role = member['role'] as String;
    final IconData icon = (member['icon'] as IconData?) ?? iconForRole(role);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F7F2),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            // ROLE ICON
            Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                color: Color(0xFF39599D),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 25,
              ),
            ),

            const SizedBox(width: 13),

            // MEMBER DETAILS
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    joinedDate,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w400,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 5),

            const Icon(Icons.chevron_right, size: 22, color: AppColor.primary),
          ],
        ),
      ),
    );
  }
}

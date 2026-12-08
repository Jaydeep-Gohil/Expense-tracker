import 'package:flutter/material.dart';

import '../constants/color.dart';

class CategoryCard extends StatelessWidget {
  final Map<String, dynamic> category;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  static IconData iconForKind(String kind) {
    return Icons.category_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final String name = category['name'] as String;
    final String kind = category['kind'] as String;
    final Color badgeColor =
        (category['color'] as Color?) ?? const Color(0xFF39599D);
    final IconData icon =
        (category['icon'] as IconData?) ?? iconForKind(kind);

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
            // CATEGORY ICON
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: badgeColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 25,
              ),
            ),

            const SizedBox(width: 13),

            // CATEGORY DETAILS
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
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
                    kind,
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

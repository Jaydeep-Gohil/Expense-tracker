import 'package:flutter/material.dart';

import '../constants/app_typography.dart';
import '../constants/color.dart';
import '../utils/formatters.dart';

class AccountCard extends StatelessWidget {
  final Map<String, dynamic> account;
  final String currencyCode;
  final VoidCallback onTap;

  const AccountCard({
    super.key,
    required this.account,
    this.currencyCode = 'INR',
    required this.onTap,
  });

  static IconData iconForKind(String kind) {
    switch (kind) {
      case 'Bank Account':
        return Icons.account_balance_outlined;
      case 'Cash':
        return Icons.payments_outlined;
      case 'Credit Card':
        return Icons.credit_card_outlined;
      case 'Digital Wallet':
        return Icons.account_balance_wallet_outlined;
      default:
        return Icons.savings_outlined;
    }
  }

  String _formatAmount(num value) =>
      AppFormatters.currency(value, currencyCode: currencyCode);

  @override
  Widget build(BuildContext context) {
    final String name = account['name'] as String;
    final String kind = account['kind'] as String;
    final num balance = account['balance'] as num;
    final num openingBalance = account['openingBalance'] as num;
    final IconData icon =
        (account['icon'] as IconData?) ?? iconForKind(kind);
    final bool isNegative = balance < 0;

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
            // ACCOUNT ICON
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

            // ACCOUNT DETAILS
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

            const SizedBox(width: 8),

            // ACCOUNT BALANCES
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatAmount(balance),
                  style: AppTypography.body.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isNegative ? BrandColor.brand11 : BrandColor.brand7,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _formatAmount(openingBalance),
                  style: AppTypography.body.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

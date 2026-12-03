import 'package:expense_tracker/constants/app_typography.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../constants/color.dart';

class TransactionCard extends StatelessWidget {
  final Map<String, dynamic> tx;

  const TransactionCard({
    super.key,
    required this.tx,
  });

  @override
  Widget build(BuildContext context) {
    final bool isIncome = tx['isIncome'] as bool;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Gray_palette.gray1,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isIncome ? BrandColor.brand6 : BrandColor.brand11,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isIncome
                  ? CupertinoIcons.chevron_down_circle
                  : CupertinoIcons.chevron_up_circle,
              color: Colors.white,
              size: 20,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx['title'],
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: BrandColor.brand1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${tx['date']} • ${tx['party']}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Gray_palette.gray7,
                  ),
                ),
              ],
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                tx['amount'].toString(),
                style: AppTypography.body.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isIncome ? BrandColor.brand7 : BrandColor.brand11,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                tx['category'],
                style: const TextStyle(
                  fontSize: 11,
                  color: Gray_palette.gray7,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

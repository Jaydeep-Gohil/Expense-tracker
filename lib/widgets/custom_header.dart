import 'package:flutter/material.dart';

import '../constants/color.dart';

class CustomHeader extends StatelessWidget {
  final String businessName;
  final String currency;
  final IconData logoIcon;
  final List<String>? businesses;
  final ValueChanged<String>? onBusinessChanged;
  final VoidCallback? onLogoTap;
  final VoidCallback? onMenuTap;

  const CustomHeader({
    super.key,
    required this.businessName,
    this.currency = 'INR',
    this.logoIcon = Icons.account_balance_wallet,
    this.businesses,
    this.onBusinessChanged,
    this.onLogoTap,
    this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // BUSINESS LOGO
        GestureDetector(
          onTap: onLogoTap,
          child: Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: BrandColor.brand1,
              shape: BoxShape.circle,
            ),
            child: Icon(
              logoIcon,
              color: Colors.white,
              size: 25,
            ),
          ),
        ),

        const SizedBox(width: 12),

        // BUSINESS NAME & CURRENCY
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (businesses != null && onBusinessChanged != null)
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  tooltip: 'Switch Business',
                  offset: const Offset(0, 44),
                  onSelected: onBusinessChanged,
                  itemBuilder: (context) {
                    return businesses!.map((business) {
                      final isSelected = business == businessName;
                      return PopupMenuItem<String>(
                        value: business,
                        child: Row(
                          children: [
                            Icon(
                              Icons.business,
                              size: 18,
                              color: isSelected
                                  ? BrandColor.brand1
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              business,
                              style: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList();
                  },
                  child: _titleRow(),
                )
              else
                _titleRow(),
              const SizedBox(height: 1),
              Text(
                currency,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: BrandColor.brand1,
                ),
              ),
            ],
          ),
        ),

        // MENU BUTTON
        IconButton(
          onPressed: onMenuTap ?? () => Scaffold.maybeOf(context)?.openEndDrawer(),
          icon: const Icon(
            Icons.menu,
            size: 26,
            color: BrandColor.brand1,
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        ),
      ],
    );
  }

  Widget _titleRow() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            businessName,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: BrandColor.brand1,
            ),
          ),
        ),
        const SizedBox(width: 4),
        const Icon(
          Icons.keyboard_arrow_down,
          color: BrandColor.brand1,
          size: 21,
        ),
      ],
    );
  }
}

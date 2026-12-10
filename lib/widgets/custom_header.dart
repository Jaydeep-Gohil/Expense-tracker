import 'package:flutter/material.dart';

import '../constants/color.dart';

class CustomHeader extends StatelessWidget {
  //Create a new Business.
  static const String createNewBusinessValue = '__create_new_business__';

  final String businessName;
  final String currency;
  final IconData logoIcon;
  final List<String>? businesses;
  final ValueChanged<String>? onBusinessChanged;
  final VoidCallback? onCreateBusiness;
  final VoidCallback? onLogoTap;
  final VoidCallback? onMenuTap;

  const CustomHeader({
    super.key,
    required this.businessName,
    this.currency = 'INR',
    this.logoIcon = Icons.account_balance_wallet,
    this.businesses,
    this.onBusinessChanged,
    this.onCreateBusiness,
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
                  offset: const Offset(0, 46),
                  color: Colors.white,
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(color: Gray_palette.gray4),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 232,
                    maxWidth: 280,
                  ),
                  onSelected: (value) {
                    if (value == createNewBusinessValue) {
                      onCreateBusiness?.call();
                    } else {
                      onBusinessChanged?.call(value);
                    }
                  },
                  itemBuilder: (context) {
                    return [
                      ...businesses!.map((business) {
                        final isSelected = business == businessName;
                        return PopupMenuItem<String>(
                          value: business,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? BrandColor.brand1
                                      : Gray_palette.gray2,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.business,
                                  size: 16,
                                  color: isSelected
                                      ? Colors.white
                                      : Gray_palette.gray7,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  business,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: BrandColor.brand1,
                                  ),
                                ),
                              ),
                              if (isSelected) ...[
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.check_rounded,
                                  size: 18,
                                  color: BrandColor.brand7,
                                ),
                              ],
                            ],
                          ),
                        );
                      }),
                      if (onCreateBusiness != null) ...[
                        const PopupMenuDivider(height: 12),
                        PopupMenuItem<String>(
                          value: createNewBusinessValue,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: const BoxDecoration(
                                  color: BrandColor.brand6,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.add,
                                  size: 17,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'Create a new Business',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: BrandColor.brand1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ];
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

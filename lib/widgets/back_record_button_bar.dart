import 'package:flutter/material.dart';

import '../constants/color.dart';


class BackRecordButtonBar extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onRecord;
  final String backLabel;
  final String recordLabel;

  const BackRecordButtonBar({
    super.key,
    required this.onBack,
    required this.onRecord,
    this.backLabel = 'Back',
    this.recordLabel = 'Record',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: BrandColor.brand1,
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Back
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onBack,
                child: Container(
                  alignment: Alignment.center,
                  color: Colors.white,
                  child: Text(
                    backLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: BrandColor.brand1,
                    ),
                  ),
                ),
              ),
            ),

            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onRecord,
                child: Container(
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: BrandColor.brand1,
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(25),
                    ),
                  ),
                  child: Text(
                    recordLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

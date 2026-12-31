import 'package:flutter/material.dart';

import '../constants/color.dart';


class BackRecordButtonBar extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onRecord;
  final String backLabel;
  final String recordLabel;
  final bool isLoading;

  const BackRecordButtonBar({
    super.key,
    required this.onBack,
    required this.onRecord,
    this.backLabel = 'Back',
    this.recordLabel = 'Record',
    this.isLoading = false,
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
                onTap: isLoading ? null : onBack,
                child: Container(
                  alignment: Alignment.center,
                  color: Colors.white,
                  child: Text(
                    backLabel,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isLoading
                          ? BrandColor.brand1.withValues(alpha: 0.5)
                          : BrandColor.brand1,
                    ),
                  ),
                ),
              ),
            ),

            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: isLoading ? null : onRecord,
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isLoading
                        ? BrandColor.brand1.withValues(alpha: 0.75)
                        : BrandColor.brand1,
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(25),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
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

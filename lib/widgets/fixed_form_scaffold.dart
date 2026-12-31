import 'package:flutter/material.dart';

import 'mountain_banner.dart';

class FixedFormScaffold extends StatelessWidget {
  final Color backgroundColor;
  final Widget form;

  final double referenceHeight;

  const FixedFormScaffold({
    super.key,
    required this.backgroundColor,
    required this.form,
    this.referenceHeight = 640,
  });

  // Width the form is designed for before any scaling is applied.
  static const double _referenceWidth = 430;

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    final keyboardOpen = keyboardHeight > 0;

    return Scaffold(
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final totalHeight = constraints.maxHeight;
            final totalWidth = constraints.maxWidth;

            // Keep the banner and form at their full normal size even when
            // the keyboard opens so the screen never shrinks or floats to the
            // middle. Only allow scrolling while the keyboard is open.
            final bannerHeight = MountainBanner.heightForWidth(totalWidth);
            final formHeight = (totalHeight - bannerHeight).clamp(
              0.0,
              totalHeight,
            );

            return SingleChildScrollView(
              physics: keyboardOpen
                  ? const ClampingScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.only(bottom: keyboardHeight),
              child: Column(
                children: [
                  SizedBox(
                    height: formHeight,
                    width: double.infinity,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        width: _referenceWidth,
                        height: referenceHeight,
                        child: form,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: bannerHeight,
                    width: double.infinity,
                    child: const MountainBanner(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

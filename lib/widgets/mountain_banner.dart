import 'package:flutter/material.dart';

/// The mountain illustration shown at the bottom of the form screens.
///
/// Every screen uses this exact widget so the banner looks identical
/// everywhere: it always fills the full width with [BoxFit.fill] at the
/// image's own aspect ratio (8688 x 1976 ≈ 4.397), so nothing is ever
/// cropped depending on screen size.
class MountainBanner extends StatelessWidget {
  const MountainBanner({super.key});

  /// Image aspect ratio (width / height).
  static const double aspectRatio = 8688 / 1976;

  /// Height the banner occupies for a given [width].
  static double heightForWidth(double width) => width / aspectRatio;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          width: double.infinity,
          height: heightForWidth(constraints.maxWidth),
          child: Image.asset(
            'assets/images/mountain_banner.png',
            fit: BoxFit.fill,
          ),
        );
      },
    );
  }
}

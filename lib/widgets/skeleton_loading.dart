import 'package:flutter/material.dart';

import '../constants/color.dart';

// Animated grey placeholder shown while data is loading (like the
// grey boxes YouTube shows before a video loads). Placeholders match
//the real cards' sizes so there is no layout jump when data arrives.
class SkeletonLoading extends StatefulWidget {
  final Widget child;

  const SkeletonLoading({super.key, required this.child});

  @override
  State<SkeletonLoading> createState() => _SkeletonLoadingState();
}

class _SkeletonLoadingState extends State<SkeletonLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final base = Color.lerp(
          Gray_palette.gray3,
          Gray_palette.gray2,
          _controller.value,
        )!;
        return SkeletonTheme(color: base, child: child!);
      },
      child: widget.child,
    );
  }
}

// Carries the animated placeholder colour down.
class SkeletonTheme extends InheritedWidget {
  final Color color;

  const SkeletonTheme({super.key, required this.color, required super.child});

  static Color of(BuildContext context) {
    final theme = context.dependOnInheritedWidgetOfExactType<SkeletonTheme>();
    return theme?.color ?? Gray_palette.gray3;
  }

  @override
  bool updateShouldNotify(SkeletonTheme oldWidget) => color != oldWidget.color;
}

/// One grey shimmering box (rectangle, pill or circle).
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final bool circular;

  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.circular = false,
  });

  const SkeletonBox.circle({super.key, required double size})
    : width = size,
      height = size,
      borderRadius = null,
      circular = true;

  SkeletonBox.line({
    super.key,
    this.width,
    required double height,
    double radius = 6,
  }) : height = height,
       borderRadius = BorderRadius.all(Radius.circular(radius)),
       circular = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: SkeletonTheme.of(context),
        shape: circular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circular ? null : borderRadius,
      ),
    );
  }
}

// Skeleton matching `TransactionCard` (dashboard recent transactions).
class TransactionCardSkeleton extends StatelessWidget {
  const TransactionCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Gray_palette.gray1,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const SkeletonBox.circle(size: 40),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox.line(width: 120, height: 14),
                const SizedBox(height: 7),
                SkeletonBox.line(width: 160, height: 11),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SkeletonBox.line(width: 56, height: 14),
              const SizedBox(height: 7),
              SkeletonBox.line(width: 44, height: 11),
            ],
          ),
        ],
      ),
    );
  }
}

// Skeleton matching `AccountCard` / `ProjectCard` list rows.
class ListCardSkeleton extends StatelessWidget {
  // Show the trailing chevron (project cards) vs balances (account cards).
  final bool showChevron;

  const ListCardSkeleton({super.key, this.showChevron = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: Gray_palette.gray1,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const SkeletonBox.circle(size: 50),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox.line(width: 130, height: 13),
                const SizedBox(height: 7),
                SkeletonBox.line(width: 80, height: 10),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (showChevron)
            SkeletonBox.line(width: 20, height: 20, radius: 6)
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SkeletonBox.line(width: 64, height: 14),
                const SizedBox(height: 6),
                SkeletonBox.line(width: 48, height: 10),
              ],
            ),
        ],
      ),
    );
  }
}

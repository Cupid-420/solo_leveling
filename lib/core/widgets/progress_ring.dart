import 'package:flutter/material.dart';

/// Circular progress indicator with a percentage label in the center.
/// Used on goal cards/detail screens to show completion percentage.
class ProgressRing extends StatelessWidget {
  final double percent; // 0.0 - 1.0
  final double size;
  final Color? color;

  const ProgressRing({
    super.key,
    required this.percent,
    this.size = 56,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ringColor = color ?? theme.colorScheme.primary;
    final clamped = percent.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: clamped,
              strokeWidth: 5,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation(ringColor),
            ),
          ),
          Text(
            '${(clamped * 100).round()}%',
            style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../../core/constants/index.dart';

/// A frosted-glass surface card with optional neon border accent.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? accentBorderColor;
  final double borderRadius;
  final List<BoxShadow>? shadow;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.accentBorderColor,
    this.borderRadius = 16,
    this.shadow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: accentBorderColor ?? AppColors.borderSubtle,
          width: accentBorderColor != null ? 1.5 : 1.0,
        ),
        boxShadow: shadow ?? AppShadows.cardLow,
      ),
      child: child,
    );
  }
}

import 'package:flutter/material.dart';
import '../../../core/constants/index.dart';

/// A borderline button for secondary and destructive actions.
class GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color? borderColor;
  final Color? labelColor;
  final IconData? leadingIcon;

  const GhostButton({
    super.key,
    required this.label,
    required this.onTap,
    this.borderColor,
    this.labelColor,
    this.leadingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedBorder = borderColor ?? AppColors.borderSubtle;
    final resolvedLabel = labelColor ?? AppColors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: resolvedBorder),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingIcon != null) ...[
              Icon(leadingIcon, size: 16, color: resolvedLabel),
              const SizedBox(width: 6),
            ],
            Text(label,
                style: AppTypography.headingS.copyWith(color: resolvedLabel)),
          ],
        ),
      ),
    );
  }
}

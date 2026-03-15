import 'package:flutter/material.dart';
import '../../../core/constants/index.dart';

/// A dashed-border drop zone for MT5 CSV file imports.
class CsvDropZone extends StatelessWidget {
  final VoidCallback onTap;
  final bool isDragging;

  const CsvDropZone({super.key, required this.onTap, this.isDragging = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.normal,
        curve: AppMotion.enterCurve,
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        decoration: BoxDecoration(
          color: isDragging
              ? AppColors.accentBlue.withValues(alpha: 0.08)
              : AppColors.backgroundSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDragging ? AppColors.accentBlue : AppColors.borderSubtle,
            width: isDragging ? 1.5 : 1.0,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.upload_file_outlined,
              size: 40,
              color: isDragging ? AppColors.accentBlue : AppColors.textSecondary,
            ),
            const SizedBox(height: 12),
            Text(
              'Import MT5 Statement',
              style:
                  AppTypography.headingM.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap to browse or drop your CSV file here',
              style:
                  AppTypography.bodyM.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

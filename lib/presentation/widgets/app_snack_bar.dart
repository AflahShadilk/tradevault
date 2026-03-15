import 'package:flutter/material.dart';
import '../../../core/constants/index.dart';

/// Displays a globally consistent snack bar. Call from anywhere in the app.
abstract class AppSnackBar {
  static void success(BuildContext context, String message) {
    _show(context, message, AppColors.profitGreen, Icons.check_circle_outline);
  }

  static void error(BuildContext context, String message) {
    _show(context, message, AppColors.lossRed, Icons.error_outline);
  }

  static void info(BuildContext context, String message) {
    _show(context, message, AppColors.accentBlue, Icons.info_outline);
  }

  static void _show(
      BuildContext context, String message, Color color, IconData icon) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message,
                  style: AppTypography.bodyM.copyWith(color: AppColors.textPrimary)),
            ),
          ],
        ),
        backgroundColor: AppColors.backgroundSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: color.withValues(alpha: 0.4)),
        ),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

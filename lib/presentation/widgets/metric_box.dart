import 'package:flutter/material.dart';
import '../../../core/constants/index.dart';
import 'glass_card.dart';

/// A KPI tile: label on top, large metric value below, optional trend indicator.
class MetricBox extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final TrendDirection? trend;
  final String? subtext;

  const MetricBox({
    super.key,
    required this.label,
    required this.value,
    this.valueColor = AppColors.textPrimary,
    this.trend,
    this.subtext,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.labelM.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(value, style: AppTypography.displayL.copyWith(color: valueColor)),
              if (trend != null) ...[
                const SizedBox(width: 8),
                trendIndicator(),
              ],
            ],
          ),
          if (subtext != null) ...[
            const SizedBox(height: 4),
            Text(subtext!, style: AppTypography.caption.copyWith(color: AppColors.textMuted)),
          ],
        ],
      ),
    );
  }

  Widget trendIndicator() {
    final isUp = trend == TrendDirection.up;
    return Icon(
      isUp ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
      color: isUp ? AppColors.profitGreen : AppColors.lossRed,
      size: 18,
    );
  }
}

enum TrendDirection { up, down }

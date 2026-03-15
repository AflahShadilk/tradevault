import 'package:flutter/material.dart';
import '../../../core/constants/index.dart';
import '../../../domain/entities/trade.dart';

/// Displays a trade direction (BUY/SELL) as a colour-coded pill badge.
class TradeDirectionBadge extends StatelessWidget {
  final TradeDirection direction;

  const TradeDirectionBadge({super.key, required this.direction});

  bool get _isBuy => direction == TradeDirection.buy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _isBuy
            ? AppColors.accentBlue.withValues(alpha: 0.15)
            : AppColors.lossRed.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _isBuy ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: 11,
            color: _isBuy ? AppColors.accentBlue : AppColors.lossRed,
          ),
          const SizedBox(width: 4),
          Text(
            _isBuy ? 'BUY' : 'SELL',
            style: AppTypography.labelM.copyWith(
              color: _isBuy ? AppColors.accentBlue : AppColors.lossRed,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../../core/constants/index.dart';

/// A compact colour-coded chip that shows a profit or loss figure.
class ProfitChip extends StatelessWidget {
  final double amount;
  final String currencySymbol;

  const ProfitChip({
    super.key,
    required this.amount,
    this.currencySymbol = '\$',
  });

  bool get _isProfit => amount >= 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _isProfit ? AppColors.profitGreenMuted : AppColors.lossRedMuted,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: (_isProfit ? AppColors.profitGreen : AppColors.lossRed)
              .withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        '${_isProfit ? '+' : ''}$currencySymbol${amount.toStringAsFixed(2)}',
        style: AppTypography.monoMedium.copyWith(
          color: _isProfit ? AppColors.profitGreen : AppColors.lossRed,
        ),
      ),
    );
  }
}

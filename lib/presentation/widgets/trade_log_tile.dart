import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/index.dart';
import '../../../domain/entities/trade.dart';
import 'glass_card.dart';
import 'profit_chip.dart';
import 'trade_direction_badge.dart';

/// A single row in the trade history list. Shows symbol, direction, time held, and P&L.
class TradeLogTile extends StatelessWidget {
  final Trade trade;
  final VoidCallback onTap;

  const TradeLogTile({super.key, required this.trade, required this.onTap});

  String holdingLabel() {
    final duration = trade.closeTime.difference(trade.openTime);
    if (duration.inDays > 0) {
      return '${duration.inDays}d ${duration.inHours.remainder(24)}h';
    }
    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
    }
    return '${duration.inMinutes}m';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            symbolAvatar(),
            const SizedBox(width: 12),
            Expanded(child: tradeInfo()),
            ProfitChip(amount: trade.profit),
          ],
        ),
      ),
    );
  }

  Widget symbolAvatar() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.backgroundElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      alignment: Alignment.center,
      child: Text(
        trade.symbol.length > 3 ? trade.symbol.substring(0, 3) : trade.symbol,
        style: AppTypography.labelM.copyWith(
          color: AppColors.textPrimary,
          letterSpacing: 0,
        ),
      ),
    );
  }

  Widget tradeInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(trade.symbol,
                style:
                    AppTypography.headingS.copyWith(color: AppColors.textPrimary)),
            const SizedBox(width: 8),
            TradeDirectionBadge(direction: trade.direction),
          ],
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            Text(
              DateFormat('dd MMM · HH:mm').format(trade.openTime),
              style: AppTypography.caption.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(width: 8),
            Text(
              '· ${holdingLabel()}',
              style: AppTypography.caption.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../../../core/constants/index.dart';
import '../../../domain/entities/journal_entry.dart';

/// A horizontally scrollable set of emotion chips for per-trade annotation.
class EmotionSelector extends StatelessWidget {
  final TradeEmotion? selected;
  final ValueChanged<TradeEmotion> onSelected;

  const EmotionSelector({super.key, required this.onSelected, this.selected});

  static const _options = [
    (TradeEmotion.calm, '😌 Calm'),
    (TradeEmotion.confident, '💪 Confident'),
    (TradeEmotion.anxious, '😰 Anxious'),
    (TradeEmotion.fearful, '😨 Fearful'),
    (TradeEmotion.greedy, '🤑 Greedy'),
    (TradeEmotion.revengeful, '😤 Revenge'),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _options.map((option) {
          final (emotion, label) = option;
          final isActive = selected == emotion;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelected(emotion),
              child: AnimatedContainer(
                duration: AppMotion.fast,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.accentBlue.withValues(alpha: 0.15)
                      : AppColors.backgroundElevated,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive ? AppColors.accentBlue : AppColors.borderSubtle,
                    width: isActive ? 1.5 : 1.0,
                  ),
                ),
                child: Text(label,
                    style: AppTypography.bodyM.copyWith(
                      color:
                          isActive ? AppColors.accentBlue : AppColors.textSecondary,
                    )),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

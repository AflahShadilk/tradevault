import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/index.dart';

/// A tappable date field that opens a styled bottom-sheet calendar.
class AppDatePicker extends StatelessWidget {
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final String placeholder;
  final DateTime? firstDate;
  final DateTime? lastDate;

  const AppDatePicker({
    super.key,
    required this.onDateSelected,
    this.selectedDate,
    this.placeholder = 'Select date',
    this.firstDate,
    this.lastDate,
  });

  String formattedDate() {
    if (selectedDate == null) return placeholder;
    return DateFormat('dd MMM yyyy').format(selectedDate!);
  }

  Future<void> openCalendar(BuildContext context) async {
    final result = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: firstDate ?? DateTime(2000),
      lastDate: lastDate ?? DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.accentBlue,
            surface: AppColors.backgroundSurface,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (result != null) onDateSelected(result);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openCalendar(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.backgroundElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined,
                size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 10),
            Text(
              formattedDate(),
              style: AppTypography.bodyM.copyWith(
                color: selectedDate != null
                    ? AppColors.textPrimary
                    : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

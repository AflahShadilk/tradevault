import 'package:flutter/material.dart';
import '../../../core/constants/index.dart';

/// A tappable time field that opens a themed time picker dialog.
class AppTimePicker extends StatelessWidget {
  final TimeOfDay? selectedTime;
  final ValueChanged<TimeOfDay> onTimeSelected;
  final String placeholder;

  const AppTimePicker({
    super.key,
    required this.onTimeSelected,
    this.selectedTime,
    this.placeholder = 'Select time',
  });

  String formattedTime() {
    if (selectedTime == null) return placeholder;
    final hour = selectedTime!.hour.toString().padLeft(2, '0');
    final minute = selectedTime!.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> openTimePicker(BuildContext context) async {
    final result = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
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
    if (result != null) onTimeSelected(result);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openTimePicker(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.backgroundElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time_outlined,
                size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 10),
            Text(
              formattedTime(),
              style: AppTypography.mono.copyWith(
                color: selectedTime != null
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

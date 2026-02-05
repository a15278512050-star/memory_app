import 'package:flutter/material.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:intl/intl.dart';

/// 时间选择器组件
class TimePickerWidget extends StatelessWidget {
  final DateTime? selectedDateTime;
  final ValueChanged<DateTime> onDateTimeChanged;

  const TimePickerWidget({
    super.key,
    this.selectedDateTime,
    required this.onDateTimeChanged,
  });

  Future<void> _selectDateTime(BuildContext context) async {
    final now = DateTime.now();
    final initialDate = selectedDateTime ?? now;

    // 选择日期
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.starryPurple,
              onPrimary: Colors.white,
              surface: AppColors.darkSurface,
              onSurface: AppColors.textPrimary,
            ),
            // ignore: deprecated_member_use
            dialogBackgroundColor: AppColors.darkBackground,
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null || !context.mounted) return;

    // 选择时间
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.starryPurple,
              onPrimary: Colors.white,
              surface: AppColors.darkSurface,
              onSurface: AppColors.textPrimary,
            ),
            // ignore: deprecated_member_use
            dialogBackgroundColor: AppColors.darkBackground,
          ),
          child: child!,
        );
      },
    );

    if (pickedTime == null || !context.mounted) return;

    // 合并日期和时间
    final newDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    onDateTimeChanged(newDateTime);
  }

  @override
  Widget build(BuildContext context) {
    final displayText = selectedDateTime != null
        ? DateFormat('yyyy年MM月dd日 HH:mm').format(selectedDateTime!)
        : '选择时间';

    return GestureDetector(
      onTap: () => _selectDateTime(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.glassWhite.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selectedDateTime != null
                ? AppColors.starryPurple.withValues(alpha: 0.5)
                : AppColors.glassBorder,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today,
              color: selectedDateTime != null
                  ? AppColors.starryPurple
                  : AppColors.textTertiary,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                displayText,
                style: AppTextStyles.bodyLarge.copyWith(
                  color: selectedDateTime != null
                      ? AppColors.textPrimary
                      : AppColors.textTertiary,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: AppColors.textTertiary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

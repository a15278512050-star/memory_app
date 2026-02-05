import 'package:flutter/material.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';

/// 颜色选择器组件
/// 5种颜色可选
class ColorPickerWidget extends StatelessWidget {
  final int selectedColorIndex;
  final ValueChanged<int> onColorChanged;

  const ColorPickerWidget({
    super.key,
    required this.selectedColorIndex,
    required this.onColorChanged,
  });

  // 5种可选颜色
  static const List<Color> _colors = [
    AppColors.starryPurple, // 星空紫
    AppColors.amberWarmth, // 琥珀橙
    AppColors.oceanBlue, // 深海蓝
    AppColors.forestGreen, // 森林绿
    AppColors.rosePink, // 玫瑰粉
  ];

  static const List<String> _colorNames = [
    '星空紫',
    '琥珀橙',
    '深海蓝',
    '森林绿',
    '玫瑰粉',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '选择颜色',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(_colors.length, (index) {
            return _buildColorOption(index);
          }),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            _colorNames[selectedColorIndex],
            style: AppTextStyles.bodySmall.copyWith(
              color: _colors[selectedColorIndex],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildColorOption(int index) {
    final color = _colors[index];
    final isSelected = index == selectedColorIndex;

    return GestureDetector(
      onTap: () => onColorChanged(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: isSelected ? 48 : 40,
        height: isSelected ? 48 : 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? Colors.white : Colors.transparent,
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: isSelected ? 0.6 : 0.3),
              blurRadius: isSelected ? 12 : 8,
              spreadRadius: isSelected ? 2 : 0,
            ),
          ],
        ),
        child: isSelected
            ? const Icon(
                Icons.check,
                color: Colors.white,
                size: 24,
              )
            : null,
      ),
    );
  }
}

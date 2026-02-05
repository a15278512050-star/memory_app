import 'package:flutter/material.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';

/// 背景色选择器
/// 5种颜色可选
class BackgroundColorPicker extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onColorSelected;

  const BackgroundColorPicker({
    super.key,
    required this.selectedIndex,
    required this.onColorSelected,
  });

  // 5种背景色配置
  static const List<Color> _colors = [
    AppColors.starryPurple,
    AppColors.amberWarmth,
    AppColors.deepOcean,
    AppColors.forestGreen,
    AppColors.rosePink,
  ];

  static const List<String> _colorNames = [
    '星空紫',
    '琥珀橙',
    '深海蓝',
    '森林绿',
    '玫瑰粉',
  ];

  /// 获取背景渐变
  static LinearGradient getBackgroundGradient(int index) {
    final color = _colors[index % _colors.length];
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        color.withValues(alpha: 0.3),
        color.withValues(alpha: 0.1),
        AppColors.darkBackground.withValues(alpha: 0.9),
      ],
      stops: const [0.0, 0.5, 1.0],
    );
  }

  /// 获取纯色背景
  static Color getBackgroundColor(int index) {
    return _colors[index % _colors.length].withValues(alpha: 0.15);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.darkSurface.withValues(alpha: 0.9),
        border: const Border(
          top: BorderSide(
            color: AppColors.glassBorder,
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 标题
            Text(
              '选择背景色',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),

            // 颜色选择行
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(_colors.length, (index) {
                return _buildColorOption(index);
              }),
            ),

            const SizedBox(height: 8),

            // 颜色名称
            Text(
              _colorNames[selectedIndex],
              style: AppTextStyles.bodySmall.copyWith(
                color: _colors[selectedIndex],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorOption(int index) {
    final color = _colors[index];
    final isSelected = index == selectedIndex;

    return GestureDetector(
      onTap: () => onColorSelected(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: isSelected ? 56 : 48,
        height: isSelected ? 56 : 48,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color,
              color.withValues(alpha: 0.7),
            ],
          ),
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
                size: 28,
              )
            : null,
      ),
    );
  }
}

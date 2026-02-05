import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';

/// 封面选择器组件
/// 支持5种默认颜色选择 + 自定义图片上传
class BookCoverPicker extends StatefulWidget {
  final int selectedIndex;
  final String? customCoverPath;
  final ValueChanged<int> onColorSelected;
  final ValueChanged<String?>? onCustomCoverSelected;

  const BookCoverPicker({
    super.key,
    required this.selectedIndex,
    this.customCoverPath,
    required this.onColorSelected,
    this.onCustomCoverSelected,
  });

  @override
  State<BookCoverPicker> createState() => _BookCoverPickerState();
}

class _BookCoverPickerState extends State<BookCoverPicker> {
  final ImagePicker _picker = ImagePicker();

  // 5种封面颜色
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

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (image != null) {
        widget.onCustomCoverSelected?.call(image.path);
      }
    } catch (e) {
      // 处理错误
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('选择图片失败: $e')),
        );
      }
    }
  }

  bool get _hasCustomCover =>
      widget.customCoverPath != null && widget.customCoverPath!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '选择封面',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        
        // 颜色选项
        Row(
          children: List.generate(_colors.length, (index) {
            return _buildColorOption(index);
          }),
        ),
        
        const SizedBox(height: 16),
        
        // 自定义封面选项
        _buildCustomCoverOption(),
        
        const SizedBox(height: 8),
        
        // 当前选择提示
        Text(
          _hasCustomCover
              ? '自定义封面'
              : _colorNames[widget.selectedIndex],
          style: AppTextStyles.bodySmall.copyWith(
            color: _hasCustomCover
                ? AppColors.deepOcean
                : _colors[widget.selectedIndex],
          ),
        ),
      ],
    );
  }

  Widget _buildColorOption(int index) {
    final color = _colors[index];
    final isSelected = index == widget.selectedIndex && !_hasCustomCover;

    return GestureDetector(
      onTap: () {
        // 选择颜色时清除自定义封面
        widget.onCustomCoverSelected?.call(null);
        widget.onColorSelected(index);
      },
      child: Container(
        width: 50,
        height: 70,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              color.withValues(alpha: 0.9),
              color,
              color.withValues(alpha: 0.8),
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(3),
            right: Radius.circular(1),
          ),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: isSelected ? 0.6 : 0.3),
              blurRadius: isSelected ? 8 : 4,
              offset: const Offset(2, 3),
            ),
          ],
        ),
        child: isSelected
            ? const Center(
                child: Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 24,
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildCustomCoverOption() {
    final isSelected = _hasCustomCover;

    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: 80,
        height: 100,
        decoration: BoxDecoration(
          color: AppColors.darkSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.deepOcean : AppColors.glassBorder,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: AppColors.deepOcean.withValues(alpha: 0.4),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: _hasCustomCover
            ? _buildCustomCoverPreview()
            : _buildUploadPlaceholder(),
      ),
    );
  }

  Widget _buildUploadPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate,
          color: AppColors.textTertiary,
          size: 28,
        ),
        const SizedBox(height: 8),
        Text(
          '上传封面',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomCoverPreview() {
    if (kIsWeb) {
      // Web 平台
      return ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Image.network(
          widget.customCoverPath!,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            return _buildUploadPlaceholder();
          },
        ),
      );
    } else {
      // 移动端
      return ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Image.file(
          File(widget.customCoverPath!),
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            return _buildUploadPlaceholder();
          },
        ),
      );
    }
  }
}

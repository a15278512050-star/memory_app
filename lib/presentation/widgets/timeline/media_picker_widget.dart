import 'package:flutter/material.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';

/// 媒体选择器组件
/// 支持图片和视频选择
class MediaPickerWidget extends StatelessWidget {
  final List<String> mediaPaths;
  final ValueChanged<List<String>> onMediaChanged;

  const MediaPickerWidget({
    super.key,
    required this.mediaPaths,
    required this.onMediaChanged,
  });

  Future<void> _pickMedia(BuildContext context) async {
    // Web平台使用文件选择器
    // 移动端使用image_picker
    // 这里简化处理，使用模拟数据
    
    // 模拟选择媒体文件
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: Text(
          '选择媒体',
          style: AppTextStyles.bodyLarge.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          '媒体选择功能需要添加file_selector/image_picker依赖。\n当前为演示模式。',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              '取消',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              // 模拟添加一个媒体文件
              final newPaths = List<String>.from(mediaPaths);
              newPaths.add('mock_image_${DateTime.now().millisecondsSinceEpoch}.jpg');
              onMediaChanged(newPaths);
              Navigator.pop(context);
            },
            child: Text(
              '添加示例',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.starryPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _removeMedia(int index) {
    final newPaths = List<String>.from(mediaPaths);
    newPaths.removeAt(index);
    onMediaChanged(newPaths);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '媒体文件',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            if (mediaPaths.isNotEmpty)
              Text(
                '${mediaPaths.length} 个文件',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        
        // 媒体列表
        if (mediaPaths.isNotEmpty) ...[
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: mediaPaths.length,
              itemBuilder: (context, index) {
                return _buildMediaItem(context, index);
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
        
        // 添加按钮
        GestureDetector(
          onTap: () => _pickMedia(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.glassWhite.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.glassBorder,
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.add_photo_alternate,
                  color: AppColors.starryPurple,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '添加图片或视频',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.starryPurple,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMediaItem(BuildContext context, int index) {
    final path = mediaPaths[index];
    final isVideo = path.toLowerCase().endsWith('.mp4') ||
        path.toLowerCase().endsWith('.mov') ||
        path.toLowerCase().endsWith('.avi');

    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: AppColors.glassWhite.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.glassBorder,
          width: 1,
        ),
      ),
      child: Stack(
        children: [
          // 媒体预览
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 100,
              height: 100,
              color: AppColors.darkSurfaceVariant,
              child: Center(
                child: Icon(
                  isVideo ? Icons.videocam : Icons.image,
                  color: AppColors.starryPurple.withValues(alpha: 0.5),
                  size: 32,
                ),
              ),
            ),
          ),
          
          // 视频标识
          if (isVideo)
            Positioned(
              bottom: 4,
              left: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          
          // 删除按钮
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: () => _removeMedia(index),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

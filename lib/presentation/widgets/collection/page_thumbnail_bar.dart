import 'package:flutter/material.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/data/models/collection_model.dart';
import 'package:memory_app/presentation/widgets/collection/background_color_picker.dart';

/// 页面缩略图导航栏
class PageThumbnailBar extends StatelessWidget {
  final List<CollectionItemPage> pages;
  final int currentIndex;
  final ValueChanged<int> onPageSelected;
  final VoidCallback? onAddPage;
  final VoidCallback? onDeletePage;

  const PageThumbnailBar({
    super.key,
    required this.pages,
    required this.currentIndex,
    required this.onPageSelected,
    this.onAddPage,
    this.onDeletePage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        // ignore: deprecated_member_use
        color: AppColors.darkSurface,
        border: Border(
          top: BorderSide(
            color: AppColors.glassBorder,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // 页面列表
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: pages.length,
              itemBuilder: (context, index) {
                return _buildThumbnail(context, index);
              },
            ),
          ),

          // 分隔线
          Container(
            width: 1,
            height: 50,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: AppColors.glassBorder,
          ),

          // 添加按钮
          _buildAddButton(),
        ],
      ),
    );
  }

  Widget _buildThumbnail(BuildContext context, int index) {
    final page = pages[index];
    final isSelected = index == currentIndex;

    return GestureDetector(
      onTap: () => onPageSelected(index),
      onLongPress: () => _showDeleteDialog(context, index),
      child: Container(
        width: 60,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? AppColors.deepOcean
                : AppColors.glassBorder,
            width: isSelected ? 3 : 1,
          ),
          gradient: BackgroundColorPicker.getBackgroundGradient(
            page.backgroundColorIndex,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 页面内容预览
            if (page.imagePath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(
                  page.imagePath!,
                  fit: BoxFit.cover,
                  width: 56,
                  height: 64,
                  errorBuilder: (_, __, ___) => _buildPlaceholder(page),
                ),
              )
            else if (page.videoPath != null)
              const Icon(
                Icons.videocam,
                color: Colors.white54,
                size: 24,
              )
            else if (page.content != null && page.content!.isNotEmpty)
              Text(
                page.content!.substring(
                  0,
                  page.content!.length > 10 ? 10 : page.content!.length,
                ),
                style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.white54,
                  fontSize: 10,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              )
            else
              _buildPlaceholder(page),

            // 页码指示器
            Positioned(
              bottom: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.deepOcean
                      : Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${index + 1}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(CollectionItemPage page) {
    return Icon(
      page.videoPath != null ? Icons.videocam : Icons.image,
      color: Colors.white.withValues(alpha: 0.3),
      size: 24,
    );
  }

  Widget _buildAddButton() {
    return GestureDetector(
      onTap: onAddPage,
      child: Container(
        width: 60,
        height: 64,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.deepOcean.withValues(alpha: 0.5),
            width: 2,
            style: BorderStyle.solid,
          ),
          color: AppColors.deepOcean.withValues(alpha: 0.1),
        ),
        child: const Icon(
          Icons.add,
          color: AppColors.deepOcean,
          size: 28,
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, int index) {
    if (pages.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('至少保留一页')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: Text(
          '删除页面',
          style: AppTextStyles.headlineSmall.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          '确定要删除第 ${index + 1} 页吗？此操作不可恢复。',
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
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onDeletePage?.call();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}



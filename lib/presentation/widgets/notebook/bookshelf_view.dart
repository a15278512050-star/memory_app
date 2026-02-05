import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/core/utils/responsive_utils.dart';
import 'package:memory_app/data/models/notebook_model.dart';

/// 书架视图组件 - 网格卡片布局
/// 模仿小说阅读App的书架风格
class BookshelfView extends StatelessWidget {
  final List<Notebook> notebooks;
  final VoidCallback? onAddNotebook;
  final ValueChanged<Notebook>? onNotebookTap;
  final ValueChanged<Notebook>? onNotebookEdit;
  final ValueChanged<Notebook>? onCoverUpload;
  final ValueChanged<Notebook>? onNotebookDelete;

  const BookshelfView({
    super.key,
    required this.notebooks,
    this.onAddNotebook,
    this.onNotebookTap,
    this.onNotebookEdit,
    this.onCoverUpload,
    this.onNotebookDelete,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 书架标题
          _buildHeader(),
          
          const SizedBox(height: 20),
          
          // 笔记本网格
          notebooks.isEmpty 
              ? _buildEmptyState()
              : _buildNotebookGrid(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: AppColors.oceanGradient,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.menu_book,
            color: Colors.white,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '我的书架',
                style: AppTextStyles.headlineSmall.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${notebooks.length} 本笔记本',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
        // 添加按钮
        GestureDetector(
          onTap: onAddNotebook,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: AppColors.oceanGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.deepOcean.withValues(alpha: 0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.add,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  '新建',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotebookGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = ResponsiveUtils.getGridCrossAxisCount(
          context,
          minCount: 2,
        );
        final spacing = ResponsiveUtils.getResponsiveSpacing(context);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 0.65,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
          ),
          itemCount: notebooks.length + 1, // +1 用于添加按钮
          itemBuilder: (context, index) {
            if (index == notebooks.length) {
              return _buildAddCard();
            }
            return _buildNotebookCard(context, notebooks[index]);
          },
        );
      },
    );
  }

  Widget _buildNotebookCard(BuildContext context, Notebook notebook) {
    final hasCover = notebook.coverImagePath != null && notebook.coverImagePath!.isNotEmpty;
    
    return GestureDetector(
      onTap: () => onNotebookTap?.call(notebook),
      onLongPress: () => _showOptionsMenu(context, notebook),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 封面卡片
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: hasCover
                    ? _buildCoverImage(notebook.coverImagePath!)
                    : _buildDefaultCover(notebook),
              ),
            ),
          ),
          
          const SizedBox(height: 10),
          
          // 标题
          Text(
            notebook.title,
            style: AppTextStyles.bodyMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          
          const SizedBox(height: 4),
          
          // 副标题/笔记数
          Row(
            children: [
              Text(
                '${notebook.noteCount} 篇笔记',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
              if (notebook.description != null && notebook.description!.isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    notebook.description!,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textTertiary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCoverImage(String path) {
    if (kIsWeb) {
      // Web 平台使用网络图片或 base64
      return Image.network(
        path,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholderCover();
        },
      );
    } else {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholderCover();
        },
      );
    }
  }

  Widget _buildDefaultCover(Notebook notebook) {
    final colors = [
      AppColors.starryPurple,
      AppColors.amberWarmth,
      AppColors.deepOcean,
      AppColors.forestGreen,
      AppColors.rosePink,
    ];
    final color = colors[notebook.colorIndex % colors.length];
    
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color,
            color.withValues(alpha: 0.7),
          ],
        ),
      ),
      child: Stack(
        children: [
          // 装饰图案
          Positioned(
            right: -20,
            bottom: -20,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
          ),
          Positioned(
            left: -10,
            top: -10,
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          // 标题
          Center(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                notebook.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      color: Colors.black26,
                      blurRadius: 4,
                      offset: Offset(1, 1),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderCover() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.darkSurface,
      child: const Icon(
        Icons.image_not_supported,
        color: AppColors.textDisabled,
        size: 40,
      ),
    );
  }

  Widget _buildAddCard() {
    return GestureDetector(
      onTap: onAddNotebook,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.glassBorder,
            width: 2,
            style: BorderStyle.solid,
          ),
          color: AppColors.darkSurface.withValues(alpha: 0.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_circle_outline,
              size: 48,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 12),
            Text(
              '新建笔记本',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOptionsMenu(BuildContext context, Notebook notebook) {
    // 显示选项菜单
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.white),
              title: Text(
                '编辑',
                style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                onNotebookEdit?.call(notebook);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: Text(
                '删除',
                style: AppTextStyles.bodyMedium.copyWith(color: Colors.red),
              ),
              onTap: () {
                Navigator.pop(context);
                onNotebookDelete?.call(notebook);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return EmptyBookshelf(onAddNotebook: onAddNotebook);
  }
}

/// 空书架状态 - 公共组件
class EmptyBookshelf extends StatelessWidget {
  final VoidCallback? onAddNotebook;

  const EmptyBookshelf({super.key, this.onAddNotebook});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.menu_book_outlined,
            size: 80,
            color: AppColors.textDisabled,
          ),
          const SizedBox(height: 24),
          Text(
            '书架是空的',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '创建你的第一本笔记本',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: onAddNotebook,
            icon: const Icon(Icons.add),
            label: const Text('创建笔记本'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepOcean,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/data/models/collection_model.dart';

/// 收藏侧滑导航栏
class CollectionDrawer extends StatelessWidget {
  final List<Collection> collections;
  final String? selectedCollectionId;
  final ValueChanged<String?> onCollectionSelected;
  final VoidCallback? onAddCollection;
  final ValueChanged<Collection>? onDeleteCollection;

  const CollectionDrawer({
    super.key,
    required this.collections,
    this.selectedCollectionId,
    required this.onCollectionSelected,
    this.onAddCollection,
    this.onDeleteCollection,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.darkSurface.withValues(alpha: 0.95),
      child: SafeArea(
        child: Column(
          children: [
            // 头部
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.deepOcean.withValues(alpha: 0.3),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 1.0],
                ),
                border: const Border(
                  bottom: BorderSide(
                    color: AppColors.glassBorder,
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: AppColors.oceanGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.collections_bookmark,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '收藏分类',
                          style: AppTextStyles.headlineSmall.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${collections.length} 个分类',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 全部分类选项
            _buildAllCategoriesTile(),

            const Divider(
              color: AppColors.glassBorder,
              height: 1,
            ),

            // 分类列表
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: collections.length,
                itemBuilder: (context, index) {
                  return _buildCollectionTile(context, collections[index]);
                },
              ),
            ),

            // 底部添加按钮
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: AppColors.glassBorder,
                    width: 1,
                  ),
                ),
              ),
              child: ElevatedButton.icon(
                onPressed: onAddCollection,
                icon: const Icon(Icons.add),
                label: const Text('新建分类'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepOcean,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAllCategoriesTile() {
    final isSelected = selectedCollectionId == null;

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.deepOcean
              : AppColors.glassWhite.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.apps,
          color: isSelected ? Colors.white : AppColors.textTertiary,
          size: 20,
        ),
      ),
      title: Text(
        '全部分类',
        style: AppTextStyles.bodyLarge.copyWith(
          color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? const Icon(
              Icons.check_circle,
              color: AppColors.deepOcean,
              size: 20,
            )
          : null,
      onTap: () => onCollectionSelected(null),
    );
  }

  Widget _buildCollectionTile(BuildContext context, Collection collection) {
    final isSelected = selectedCollectionId == collection.id;
    final color = _getColorByIndex(collection.colorIndex);

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isSelected
              ? color
              : color.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(8),
          border: isSelected
              ? Border.all(color: Colors.white, width: 2)
              : null,
        ),
        child: Icon(
          Icons.folder,
          color: isSelected ? Colors.white : color,
          size: 20,
        ),
      ),
      title: Text(
        collection.name,
        style: AppTextStyles.bodyLarge.copyWith(
          color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      subtitle: Text(
        '${collection.itemCount} 个项目',
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.textTertiary,
        ),
      ),
      trailing: isSelected
          ? Icon(
              Icons.check_circle,
              color: color,
              size: 20,
            )
          : null,
      onTap: () => onCollectionSelected(collection.id),
      onLongPress: () => _showDeleteCollectionDialog(context, collection),
    );
  }

  void _showDeleteCollectionDialog(BuildContext context, Collection collection) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: Text(
          '确认删除分类',
          style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
        ),
        content: Text(
          '确定要删除分类"${collection.name}"吗？\n该分类下的所有收藏项目也将被删除。\n此操作不可恢复。',
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              '取消',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onDeleteCollection?.call(collection);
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

  Color _getColorByIndex(int index) {
    final colors = [
      AppColors.starryPurple,
      AppColors.amberWarmth,
      AppColors.deepOcean,
      AppColors.forestGreen,
      AppColors.rosePink,
    ];
    return colors[index % colors.length];
  }
}

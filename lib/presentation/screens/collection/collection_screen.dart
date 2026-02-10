import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/core/utils/responsive_utils.dart';
import 'package:memory_app/data/models/collection_model.dart';
import 'package:memory_app/data/repositories/collection_repository.dart';
import 'package:memory_app/presentation/widgets/star_background.dart';
import 'package:memory_app/presentation/widgets/collection/collection_drawer.dart';
import 'package:memory_app/presentation/widgets/collection/collection_search_bar.dart';
import 'package:memory_app/presentation/widgets/collection/collection_item_card.dart';
import 'package:memory_app/presentation/widgets/collection/add_menu_button.dart';

/// 收藏页面 - 镜花缘忆（电影网站风格）
class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen>
    with TickerProviderStateMixin {
  final CollectionRepository _repository = CollectionRepository();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<Collection> _collections = [];
  List<CollectionItem> _allItems = [];
  List<CollectionItem> _filteredItems = [];
  String? _selectedCollectionId;
  String _searchQuery = '';
  bool _isLoading = true;

  // 动画控制器
  late AnimationController _fadeController;
  late AnimationController _gridController;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _loadData();
  }

  void _initAnimations() {
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _gridController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    // 重置动画控制器
    _fadeController.reset();
    _gridController.reset();

    _collections = await _repository.getAllCollections();
    _allItems = await _repository.getAllItems();
    _filterItems();

    setState(() => _isLoading = false);

    _fadeController.forward();
    _gridController.forward();
  }

  void _filterItems() {
    setState(() {
      _filteredItems = _allItems.where((item) {
        // 分类筛选
        if (_selectedCollectionId != null &&
            item.collectionId != _selectedCollectionId) {
          return false;
        }

        // 搜索筛选
        if (_searchQuery.isNotEmpty) {
          final query = _searchQuery.toLowerCase();
          return item.title.toLowerCase().contains(query) ||
              (item.description?.toLowerCase().contains(query) ?? false);
        }

        return true;
      }).toList();
    });
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query;
    });
    _filterItems();
  }

  void _onCollectionSelected(String? collectionId) {
    setState(() {
      _selectedCollectionId = collectionId;
    });
    _filterItems();
    Navigator.pop(context); // 关闭抽屉
  }

  Future<void> _onDeleteCollection(Collection collection) async {
    await _repository.deleteCollection(collection.id);
    // 如果删除的是当前选中的分类，重置选择
    if (_selectedCollectionId == collection.id) {
      setState(() {
        _selectedCollectionId = null;
      });
    }
    _loadData();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('分类"${collection.name}"已删除'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _gridController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.transparent,
      drawer: CollectionDrawer(
        collections: _collections,
        selectedCollectionId: _selectedCollectionId,
        onCollectionSelected: _onCollectionSelected,
        onAddCollection: _onAddCollection,
        onDeleteCollection: _onDeleteCollection,
      ),
      body: StarBackground(
        starCount: 50,
        child: SafeArea(
          child: Column(
            children: [
              // 搜索栏
              FadeTransition(
                opacity: _fadeController,
                child: CollectionSearchBar(
                  onSearch: _onSearch,
                  onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                ),
              ),

              // 标题栏
              FadeTransition(
                opacity: _fadeController,
                child: _buildHeader(),
              ),

              // 内容区域
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.deepOcean,
                        ),
                      )
                    : _filteredItems.isEmpty
                        ? _buildEmptyState()
                        : _buildGrid(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final selectedCollection =
        _selectedCollectionId != null && _collections.isNotEmpty
            ? _collections.firstWhere(
                (c) => c.id == _selectedCollectionId,
                orElse: () => _collections.first,
              )
            : null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedCollection?.name ?? '全部收藏',
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_filteredItems.length} 个项目',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          // 添加按钮（弹出菜单）
          AddMenuButton(
            onAddCollection: _onAddCollection,
            onAddItem: _onAddItem,
          ),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return AnimatedBuilder(
      animation: _gridController,
      builder: (context, child) {
        final crossAxisCount = ResponsiveUtils.getGridCrossAxisCount(
          context,
          minCount: 2,
        );
        final spacing = ResponsiveUtils.getResponsiveSpacing(context);
        final padding = ResponsiveUtils.getResponsivePadding(context);

        return GridView.builder(
          padding: padding,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            childAspectRatio: 0.7,
          ),
          itemCount: _filteredItems.length,
          itemBuilder: (context, index) {
            // 计算动画间隔，确保不超过1.0
            final startInterval = (index * 0.05).clamp(0.0, 0.7);
            final endInterval = (startInterval + 0.3).clamp(0.0, 1.0);

            final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(
                parent: _gridController,
                curve: Interval(
                  startInterval,
                  endInterval,
                  curve: Curves.easeOutCubic,
                ),
              ),
            );

            return AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                return Opacity(
                  opacity: animation.value.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, 30 * (1 - animation.value)),
                    child: CollectionItemCard(
                      item: _filteredItems[index],
                      onTap: () => _navigateToDetail(_filteredItems[index].id),
                      onDelete: () =>
                          _showDeleteConfirmDialog(_filteredItems[index]),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.collections_bookmark_outlined,
            size: 64,
            color: AppColors.textDisabled,
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty ? '没有找到匹配的内容' : '暂无收藏项目',
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty ? '尝试其他搜索词' : '点击右上角按钮添加收藏',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToDetail(String itemId) {
    context.push('/collection/item/$itemId');
  }

  void _onAddCollection() {
    showDialog(
      context: context,
      builder: (context) => _CollectionEditDialog(
        onSave: (name, description) async {
          final newCollection = Collection.create(
            name: name,
            description: description,
          );
          await _repository.insertCollection(newCollection);
          _loadData();
        },
      ),
    );
  }

  void _onAddItem() {
    if (_collections.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先创建一个分类')),
      );
      return;
    }
    context.push('/collection/item/new');
  }

  /// 显示删除确认对话框
  Future<void> _showDeleteConfirmDialog(CollectionItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: Text(
          '确认删除',
          style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
        ),
        content: Text(
          '确定要删除收藏项目"${item.title}"吗？\n此操作不可恢复。',
          style:
              AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              '取消',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _repository.deleteItem(item.id);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('收藏项目已删除'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

/// 分类编辑对话框
class _CollectionEditDialog extends StatefulWidget {
  final Collection? collection;
  final Function(String name, String? description) onSave;

  const _CollectionEditDialog({
    this.collection,
    required this.onSave,
  });

  @override
  State<_CollectionEditDialog> createState() => _CollectionEditDialogState();
}

class _CollectionEditDialogState extends State<_CollectionEditDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.collection?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.collection?.description ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入分类名称')),
      );
      return;
    }

    widget.onSave(
      _nameController.text.trim(),
      _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.collection != null;

    return Dialog(
      backgroundColor: AppColors.darkSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEditing ? '编辑分类' : '新建分类',
              style: AppTextStyles.headlineSmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                labelText: '分类名称',
                labelStyle: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                hintText: '输入分类名称',
                hintStyle: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textDisabled,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.glassBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.glassBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.deepOcean),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textPrimary,
              ),
              maxLines: 3,
              decoration: InputDecoration(
                labelText: '简介（可选）',
                labelStyle: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                hintText: '输入分类简介',
                hintStyle: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textDisabled,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.glassBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.glassBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.deepOcean),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      side: const BorderSide(color: AppColors.glassBorder),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('取消'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepOcean,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(isEditing ? '保存' : '创建'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

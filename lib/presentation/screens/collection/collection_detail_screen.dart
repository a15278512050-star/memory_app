import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/data/models/collection_model.dart';
import 'package:memory_app/data/repositories/collection_repository.dart';
import 'package:memory_app/presentation/widgets/collection/collection_item_card.dart';
import 'package:memory_app/presentation/widgets/star_background.dart';
import 'package:memory_app/presentation/widgets/timeline/timeline_node.dart';

/// 收藏详情页面
class CollectionDetailScreen extends StatefulWidget {
  final String collectionId;

  const CollectionDetailScreen({
    super.key,
    required this.collectionId,
  });

  @override
  State<CollectionDetailScreen> createState() => _CollectionDetailScreenState();
}

class _CollectionDetailScreenState extends State<CollectionDetailScreen>
    with TickerProviderStateMixin {
  final CollectionRepository _repository = CollectionRepository();
  Collection? _collection;
  List<CollectionItem> _items = [];
  bool _isLoading = true;

  // 动画控制器
  late AnimationController _fadeController;
  late AnimationController _listController;
  late List<Animation<double>> _itemAnimations;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _loadData();
  }

  void _initAnimations() {
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _listController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    _collection = await _repository.getCollectionById(widget.collectionId);
    _items = await _repository.getItemsByCollection(widget.collectionId);

    // 初始化列表动画
    _itemAnimations = List.generate(
      _items.length,
      (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _listController,
          curve: Interval(
            index * 0.05,
            0.6 + index * 0.05,
            curve: Curves.easeOutCubic,
          ),
        ),
      ),
    );

    setState(() => _isLoading = false);

    _fadeController.forward();
    _listController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _listController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = _collection != null
        ? TimelineNodeColors.getColor(_collection!.colorIndex)
        : AppColors.starryPurple;

    return Scaffold(
      body: StarBackground(
        starCount: 40,
        child: SafeArea(
          child: Column(
            children: [
              // 顶部导航
              FadeTransition(
                opacity: _fadeController,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          _collection?.name ?? '收藏详情',
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      // 添加项目按钮
                      IconButton(
                        onPressed: () => _navigateToAddItem(),
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                color,
                                color.withValues(alpha: 0.7),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.add_photo_alternate,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 收藏信息头部
              if (_collection != null)
                FadeTransition(
                  opacity: _fadeController,
                  child: _buildCollectionHeader(color),
                ),

              const SizedBox(height: 16),

              // 项目列表
              Expanded(
                child: _isLoading
                    ? Center(
                        child: CircularProgressIndicator(
                          color: color,
                        ),
                      )
                    : _items.isEmpty
                        ? _buildEmptyState(color)
                        : _buildItemGrid(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCollectionHeader(Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.2),
            AppColors.glassWhite.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // 封面
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: 0.6),
                  color.withValues(alpha: 0.3),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: _collection!.coverImagePath != null &&
                    _collection!.coverImagePath!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      _collection!.coverImagePath!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _buildHeaderPlaceholder(color),
                    ),
                  )
                : _buildHeaderPlaceholder(color),
          ),
          const SizedBox(width: 16),

          // 信息
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _collection!.name,
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                if (_collection!.description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _collection!.description!,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.photo_library_outlined,
                      size: 16,
                      color: color,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_items.length} 个项目',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderPlaceholder(Color color) {
    return Center(
      child: Text(
        _collection!.name.substring(0, 1),
        style: AppTextStyles.headlineMedium.copyWith(
          color: Colors.white.withValues(alpha: 0.8),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEmptyState(Color color) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.collections_outlined,
            size: 64,
            color: AppColors.textDisabled,
          ),
          const SizedBox(height: 16),
          Text(
            '还没有收藏项目',
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '点击右上角按钮添加第一个项目',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemGrid() {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.0,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return _buildItemCard(index);
              },
              childCount: _items.length,
            ),
          ),
        ),
        // 底部留白
        const SliverPadding(
          padding: EdgeInsets.only(bottom: 40),
        ),
      ],
    );
  }

  Widget _buildItemCard(int index) {
    final item = _items[index];
    final animation = _itemAnimations[index];

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Opacity(
          opacity: animation.value,
          child: Transform.scale(
            scale: 0.8 + 0.2 * animation.value,
            child: CollectionItemCard(
              item: item,
              onTap: () => _navigateToItemDetail(item.id),
            ),
          ),
        );
      },
    );
  }

  void _navigateToAddItem() {
    // TODO: 实现添加收藏项目
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('添加项目功能开发中...')),
    );
  }

  void _navigateToItemDetail(String itemId) {
    // TODO: 实现项目详情浏览
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('项目浏览功能开发中...')),
    );
  }
}

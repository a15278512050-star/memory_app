import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/data/models/memory_model.dart';
import 'package:memory_app/data/repositories/memory_repository.dart';
import 'package:memory_app/presentation/widgets/star_background.dart';
import 'package:memory_app/presentation/widgets/timeline/timeline_item.dart';
import 'package:memory_app/presentation/widgets/timeline/timeline_node.dart';
import 'package:memory_app/presentation/widgets/timeline/memory_door_overlay.dart';

/// 时间线页面 - 前尘拾忆
class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen>
    with TickerProviderStateMixin {
  final MemoryRepository _repository = MemoryRepository();
  List<Memory> _memories = [];
  bool _isLoading = true;

  // 动画控制器
  late AnimationController _fadeController;
  late AnimationController _listController;
  late List<Animation<double>> _itemAnimations;

  // 门动画遮罩层Key
  final GlobalKey<MemoryDoorOverlayState> _doorOverlayKey =
      GlobalKey<MemoryDoorOverlayState>();

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _loadMemories();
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

  Future<void> _loadMemories() async {
    // 先重置动画控制器
    _fadeController.reset();
    _listController.reset();

    setState(() => _isLoading = true);

    // 加载数据（Web使用内存，移动端使用SQLite）
    _memories = await _repository.getAllMemories();

    // 初始化列表动画
    final itemCount = _memories.length + 1; // +1 for empty node
    final step = 1.0 / itemCount;
    _itemAnimations = List.generate(
      itemCount,
      (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _listController,
          curve: Interval(
            index * step * 0.5, // 开始时间
            (index + 1) * step * 0.5 + 0.5, // 结束时间，确保不超过1
            curve: Curves.easeOutCubic,
          ),
        ),
      ),
    );

    setState(() => _isLoading = false);

    // 启动动画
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
    return Scaffold(
      body: Stack(
        children: [
          // 主内容
          StarBackground(
            starCount: 60,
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
                            child: Column(
                              children: [
                                Text(
                                  '前尘拾忆',
                                  style: AppTextStyles.headlineMedium.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_memories.length} 个回忆',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // 添加按钮
                          IconButton(
                            onPressed: () => _navigateToAddMemory(),
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: AppColors.starryGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 时间线内容
                  Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.starryPurple,
                            ),
                          )
                        : _buildTimelineList(),
                  ),
                ],
              ),
            ),
          ),

          // 门动画遮罩层
          MemoryDoorOverlay(
            key: _doorOverlayKey,
            onOpenComplete: _onDoorOpenComplete,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineList() {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index < _memories.length) {
                  return _buildTimelineRow(index);
                } else {
                  // 末端空白节点
                  return _buildEmptyNodeRow();
                }
              },
              childCount: _memories.length + 1,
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

  Widget _buildTimelineRow(int index) {
    final memory = _memories[index];
    final isLeft = index % 2 == 0;
    final animation = _itemAnimations[index];

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 左侧内容
            if (isLeft)
              Expanded(
                child: AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: animation.value,
                      child: Transform.translate(
                        offset: Offset(-20 * (1 - animation.value), 0),
                        child: TimelineItem(
                          memory: memory,
                          isLeft: true,
                          onTap: () => _navigateToDetail(memory.id),
                          onDelete: () => _showDeleteConfirmDialog(memory),
                          animation: animation,
                        ),
                      ),
                    );
                  },
                ),
              )
            else
              const Expanded(child: SizedBox()),

            // 时间线节点
            Container(
              width: 40,
              alignment: Alignment.topCenter,
              child: Column(
                children: [
                  // 节点
                  AnimatedBuilder(
                    animation: animation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: 0.5 + 0.5 * animation.value,
                        child: TimelineNode(
                          colorIndex: memory.colorIndex,
                          size: 16,
                          onTap: () => _navigateToDetail(memory.id),
                        ),
                      );
                    },
                  ),
                  // 连接线
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.starryPurple.withValues(alpha: 0.3),
                    ),
                  ),
                ],
              ),
            ),

            // 右侧内容
            if (!isLeft)
              Expanded(
                child: AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: animation.value,
                      child: Transform.translate(
                        offset: Offset(20 * (1 - animation.value), 0),
                        child: TimelineItem(
                          memory: memory,
                          isLeft: false,
                          onTap: () => _navigateToDetail(memory.id),
                          onDelete: () => _showDeleteConfirmDialog(memory),
                          animation: animation,
                        ),
                      ),
                    );
                  },
                ),
              )
            else
              const Expanded(child: SizedBox()),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyNodeRow() {
    final animation = _itemAnimations.last;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Expanded(child: SizedBox()),
          Container(
            width: 40,
            alignment: Alignment.topCenter,
            child: AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                return Transform.scale(
                  scale: 0.5 + 0.5 * animation.value,
                  child: EmptyTimelineNode(
                    size: 16,
                    onTap: () => _navigateToAddMemory(),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                return Opacity(
                  opacity: animation.value,
                  child: Transform.translate(
                    offset: Offset(20 * (1 - animation.value), 0),
                    child: AddMemoryHintItem(
                      onTap: () => _navigateToAddMemory(),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String? _pendingNavigationId;
  bool _isAddNew = false;

  void _navigateToDetail(String memoryId) {
    if (_doorOverlayKey.currentState == null) {
      context.push('/memory/$memoryId');
      return;
    }

    _pendingNavigationId = memoryId;
    _isAddNew = false;
    _doorOverlayKey.currentState?.showDoor();
  }

  void _navigateToAddMemory() {
    if (_doorOverlayKey.currentState == null) {
      context.push('/memory/edit');
      return;
    }

    _pendingNavigationId = null;
    _isAddNew = true;
    _doorOverlayKey.currentState?.showDoor();
  }

  void _onDoorOpenComplete() {
    if (_isAddNew) {
      context.push('/memory/edit');
    } else if (_pendingNavigationId != null) {
      context.push('/memory/$_pendingNavigationId');
    }
    _pendingNavigationId = null;
    _isAddNew = false;
  }

  /// 显示删除确认对话框
  Future<void> _showDeleteConfirmDialog(Memory memory) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: Text(
          '确认删除',
          style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
        ),
        content: Text(
          '确定要删除回忆"${memory.title}"吗？\n此操作不可恢复。',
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
      await _repository.deleteMemory(memory.id);
      _loadMemories();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('回忆已删除'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

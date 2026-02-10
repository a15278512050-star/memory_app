import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/data/models/memory_model.dart';
import 'package:memory_app/presentation/widgets/glass_container.dart';
import 'package:memory_app/presentation/widgets/timeline/timeline_node.dart';

/// 时间线项目卡片
class TimelineItem extends StatefulWidget {
  final Memory memory;
  final bool isLeft;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final Animation<double>? animation;

  const TimelineItem({
    super.key,
    required this.memory,
    this.isLeft = true,
    this.onTap,
    this.onDelete,
    this.animation,
  });

  @override
  State<TimelineItem> createState() => _TimelineItemState();
}

class _TimelineItemState extends State<TimelineItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onEnter() {
    setState(() => _isHovered = true);
    _controller.forward();
  }

  void _onExit() {
    setState(() => _isHovered = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy.MM.dd');
    final color = TimelineNodeColors.getColor(widget.memory.colorIndex);

    return AnimatedBuilder(
      animation: widget.animation ?? const AlwaysStoppedAnimation(1.0),
      builder: (context, child) {
        final slideOffset = widget.animation != null
            ? (1.0 - widget.animation!.value) * 50
            : 0.0;

        return Transform.translate(
          offset: Offset(
            widget.isLeft ? -slideOffset : slideOffset,
            0,
          ),
          child: Opacity(
            opacity: widget.animation?.value ?? 1.0,
            child: MouseRegion(
              onEnter: (_) => _onEnter(),
              onExit: (_) => _onExit(),
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: widget.onTap,
                onTapDown: (_) => _onEnter(),
                onTapUp: (_) => _onExit(),
                onTapCancel: () => _onExit(),
                child: AnimatedBuilder(
                  animation: _scaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation.value,
                      child: GradientGlassCard(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            color.withValues(alpha: _isHovered ? 0.15 : 0.1),
                            AppColors.glassWhite.withValues(alpha: 0.05),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // 日期标签
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  dateFormat.format(widget.memory.memoryDate),
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                                if (widget.memory.isFavorite) ...[
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.favorite,
                                    size: 14,
                                    color: AppColors.rosePink,
                                  ),
                                ],
                                const Spacer(),
                                // 删除按钮
                                if (_isHovered)
                                  GestureDetector(
                                    onTap: widget.onDelete,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.red.withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Icon(
                                        Icons.delete_outline,
                                        size: 16,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // 标题
                            Text(
                              widget.memory.title,
                              style: AppTextStyles.headlineSmall.copyWith(
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),

                            // 内容摘要
                            if (widget.memory.content != null &&
                                widget.memory.content!.isNotEmpty)
                              Text(
                                widget.memory.content!,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),

                            // 图片预览
                            if (widget.memory.imagePaths.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              _buildImagePreview(),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildImagePreview() {
    final imageCount = widget.memory.imagePaths.length;
    final displayCount = imageCount > 3 ? 3 : imageCount;

    return SizedBox(
      height: 60,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: displayCount,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isLast = index == displayCount - 1 && imageCount > 3;

          return Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.darkSurfaceVariant,
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                image: AssetImage(widget.memory.imagePaths[index]),
                fit: BoxFit.cover,
                onError: (_, __) {},
              ),
            ),
            child: isLast
                ? Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '+${imageCount - 2}',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                : null,
          );
        },
      ),
    );
  }
}

/// 添加新回忆的提示卡片
class AddMemoryHintItem extends StatelessWidget {
  final VoidCallback? onTap;

  const AddMemoryHintItem({
    super.key,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        backgroundColor: AppColors.glassWhite.withValues(alpha: 0.03),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.add_circle_outline,
              color: AppColors.textDisabled,
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              '记录新的回忆...',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textDisabled,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

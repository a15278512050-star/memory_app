import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/data/models/collection_model.dart';

/// 收藏项目卡片（紧凑卡片风格）
class CollectionItemCard extends StatefulWidget {
  final CollectionItem item;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const CollectionItemCard({
    super.key,
    required this.item,
    this.onTap,
    this.onDelete,
  });

  @override
  State<CollectionItemCard> createState() => _CollectionItemCardState();
}

class _CollectionItemCardState extends State<CollectionItemCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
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
    return MouseRegion(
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
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: _isHovered ? 8 : 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Stack(
                    children: [
                      // 封面图 - 更紧凑的宽高比
                      AspectRatio(
                        aspectRatio: 0.7,
                        child: _buildCoverImage(),
                      ),

                      // 渐变遮罩
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 45,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.85),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // 信息层
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // 标题
                              Text(
                                widget.item.title,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),

                              // 评分和日期
                              Row(
                                children: [
                                  // 评分
                                  if (widget.item.rating != null) ...[
                                    const Icon(
                                      Icons.star,
                                      color: AppColors.amberWarmth,
                                      size: 10,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      widget.item.rating!.toStringAsFixed(1),
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: AppColors.amberWarmth,
                                        fontSize: 9,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                  ],

                                  // 日期
                                  Icon(
                                    Icons.calendar_today,
                                    color: Colors.white.withValues(alpha: 0.6),
                                    size: 8,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    _formatDate(widget.item.addedAt ??
                                        widget.item.createdAt ??
                                        DateTime.now()),
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color:
                                          Colors.white.withValues(alpha: 0.6),
                                      fontSize: 8,
                                    ),
                                  ),
                                  const Spacer(),
                                  // 删除按钮
                                  if (_isHovered)
                                    GestureDetector(
                                      onTap: widget.onDelete,
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: BoxDecoration(
                                          color:
                                              Colors.red.withValues(alpha: 0.3),
                                          borderRadius:
                                              BorderRadius.circular(3),
                                        ),
                                        child: const Icon(
                                          Icons.delete_outline,
                                          size: 10,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // 悬停时的播放按钮（如果是视频）
                      if (_isHovered && widget.item.videoUrl != null)
                        Center(
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.deepOcean.withValues(alpha: 0.9),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCoverImage() {
    // 优先使用自定义封面
    if (widget.item.imagePath != null && widget.item.imagePath!.isNotEmpty) {
      // Base64图片
      if (widget.item.imagePath!.startsWith('data:image')) {
        return Image.memory(
          base64Decode(widget.item.imagePath!.split(',')[1]),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildPlaceholder();
          },
        );
      }
      // 网络图片
      else if (widget.item.imagePath!.startsWith('http')) {
        return Image.network(
          widget.item.imagePath!,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildPlaceholder();
          },
        );
      }
      // 本地文件
      else if (!kIsWeb) {
        return Image.file(
          File(widget.item.imagePath!),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildPlaceholder();
          },
        );
      }
    }

    // 使用 coverUrl
    if (widget.item.coverUrl != null && widget.item.coverUrl!.isNotEmpty) {
      return Image.network(
        widget.item.coverUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholder();
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: AppColors.darkSurfaceVariant,
            child: Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
                color: AppColors.deepOcean,
                strokeWidth: 2,
              ),
            ),
          );
        },
      );
    }

    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.darkSurfaceVariant,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              widget.item.videoUrl != null ? Icons.videocam : Icons.image,
              color: AppColors.textDisabled,
              size: 32,
            ),
            const SizedBox(height: 6),
            Text(
              widget.item.videoUrl != null ? '视频' : '图片',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textDisabled,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
  }
}

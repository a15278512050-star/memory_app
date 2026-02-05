import 'package:flutter/material.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/data/models/notebook_model.dart';

/// 书本 Spine 组件
/// 显示在书架上的书本
class BookSpine extends StatefulWidget {
  final Notebook notebook;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;

  const BookSpine({
    super.key,
    required this.notebook,
    this.onTap,
    this.onEdit,
  });

  @override
  State<BookSpine> createState() => _BookSpineState();
}

class _BookSpineState extends State<BookSpine>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pullAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _pullAnimation = Tween<double>(begin: 0.0, end: -20.0).animate(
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

  Color _getSpineColor() {
    final colors = [
      AppColors.starryPurple,
      AppColors.amberWarmth,
      AppColors.deepOcean,
      AppColors.forestGreen,
      AppColors.rosePink,
    ];
    return colors[widget.notebook.colorIndex % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final color = _getSpineColor();
    final height = 140.0 + (widget.notebook.title.length % 3) * 20;

    return MouseRegion(
      onEnter: (_) => _onEnter(),
      onExit: (_) => _onExit(),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        onLongPress: widget.onEdit,
        child: AnimatedBuilder(
          animation: _pullAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _pullAnimation.value),
              child: Container(
                width: 45,
                height: height,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      color.withValues(alpha: 0.9),
                      color,
                      color.withValues(alpha: 0.8),
                      color.withValues(alpha: 0.6),
                    ],
                    stops: const [0.0, 0.3, 0.8, 1.0],
                  ),
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(4),
                    right: Radius.circular(2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: _isHovered ? 12 : 6,
                      offset: const Offset(3, 4),
                    ),
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: _isHovered ? 8 : 4,
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // 书脊纹理
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0.1),
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.1),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // 左侧高光
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: 3,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.4),
                              Colors.white.withValues(alpha: 0.1),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // 右侧阴影
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      width: 4,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.3),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // 书名（竖排）
                    Center(
                      child: RotatedBox(
                        quarterTurns: 3,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            widget.notebook.title,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.5),
                                  blurRadius: 2,
                                  offset: const Offset(1, 1),
                                ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),

                    // 装饰线
                    Positioned(
                      top: 20,
                      left: 8,
                      right: 8,
                      child: Container(
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),

                    Positioned(
                      bottom: 20,
                      left: 8,
                      right: 8,
                      child: Container(
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),

                    // 笔记数量标记
                    Positioned(
                      bottom: 8,
                      right: 0,
                      left: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${widget.notebook.noteCount}',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: Colors.white70,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // 编辑提示
                    if (_isHovered)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: widget.onEdit,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.5),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.edit,
                              color: Colors.white,
                              size: 12,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// 添加新书本的占位组件
class AddBookSpine extends StatefulWidget {
  final VoidCallback? onTap;

  const AddBookSpine({super.key, this.onTap});

  @override
  State<AddBookSpine> createState() => _AddBookSpineState();
}

class _AddBookSpineState extends State<AddBookSpine>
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
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() => _isHovered = true);
        _controller.forward();
      },
      onExit: (_) {
        setState(() => _isHovered = false);
        _controller.reverse();
      },
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                width: 45,
                height: 160,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: AppColors.glassWhite.withValues(alpha: 0.05),
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(4),
                    right: Radius.circular(2),
                  ),
                  border: Border.all(
                    color: _isHovered
                        ? AppColors.textTertiary.withValues(alpha: 0.5)
                        : AppColors.glassBorder,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 6,
                      offset: const Offset(2, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.add,
                    color: _isHovered
                        ? AppColors.textPrimary
                        : AppColors.textTertiary,
                    size: 24,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

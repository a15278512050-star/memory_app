import 'package:flutter/material.dart';
import 'package:memory_app/core/theme/app_colors.dart';

/// 时间线节点颜色选项
class TimelineNodeColors {
  static List<Color> get colors => [
    AppColors.starryPurple,    // 0 - 星空紫
    AppColors.deepOcean,       // 1 - 深海蓝
    AppColors.amberWarmth,     // 2 - 琥珀橙
    AppColors.neonTeal,        // 3 - 霓虹青
    AppColors.rosePink,        // 4 - 玫瑰粉
  ];

  static Color getColor(int index) {
    return colors[index % colors.length];
  }
}

/// 时间线节点组件
class TimelineNode extends StatefulWidget {
  final int colorIndex;
  final double size;
  final bool isSelected;
  final bool isEmpty;
  final VoidCallback? onTap;
  final Animation<double>? animation;

  const TimelineNode({
    super.key,
    this.colorIndex = 0,
    this.size = 16,
    this.isSelected = false,
    this.isEmpty = false,
    this.onTap,
    this.animation,
  });

  @override
  State<TimelineNode> createState() => _TimelineNodeState();
}

class _TimelineNodeState extends State<TimelineNode>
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
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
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
    final color = widget.isEmpty
        ? AppColors.textDisabled
        : TimelineNodeColors.getColor(widget.colorIndex);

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
          animation: widget.animation ?? _scaleAnimation,
          builder: (context, child) {
            final scale = widget.animation?.value ?? _scaleAnimation.value;
            return Transform.scale(
              scale: _isHovered || widget.isSelected ? scale : 1.0,
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(
                        alpha: (_isHovered || widget.isSelected) ? 0.6 : 0.4,
                      ),
                      blurRadius: (_isHovered || widget.isSelected) ? 12 : 8,
                      spreadRadius: (_isHovered || widget.isSelected) ? 4 : 2,
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.5),
                    width: 2,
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

/// 带脉冲动画的时间线节点
class PulsingTimelineNode extends StatefulWidget {
  final int colorIndex;
  final double size;
  final bool isEmpty;
  final VoidCallback? onTap;

  const PulsingTimelineNode({
    super.key,
    this.colorIndex = 0,
    this.size = 16,
    this.isEmpty = false,
    this.onTap,
  });

  @override
  State<PulsingTimelineNode> createState() => _PulsingTimelineNodeState();
}

class _PulsingTimelineNodeState extends State<PulsingTimelineNode>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TimelineNode(
      colorIndex: widget.colorIndex,
      size: widget.size,
      isEmpty: widget.isEmpty,
      onTap: widget.onTap,
      animation: _pulseAnimation,
    );
  }
}

/// 末端空白节点（用于添加新回忆）
class EmptyTimelineNode extends StatelessWidget {
  final double size;
  final VoidCallback? onTap;

  const EmptyTimelineNode({
    super.key,
    this.size = 16,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TimelineNode(
      colorIndex: 0,
      size: size,
      isEmpty: true,
      onTap: onTap,
    );
  }
}

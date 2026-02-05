import 'package:flutter/material.dart';
import 'package:memory_app/core/theme/app_colors.dart';

/// 时间线绘制组件
class TimelinePainter extends CustomPainter {
  final double progress;
  final double nodeRadius;

  TimelinePainter({
    this.progress = 1.0,
    this.nodeRadius = 8,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;

    // 创建星空紫渐变
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        AppColors.starryPurple.withValues(alpha: 0.3),
        AppColors.starryPurple,
        AppColors.starryPurpleDark,
        AppColors.starryPurple.withValues(alpha: 0.3),
      ],
    );

    // 绘制发光效果
    final glowPaint = Paint()
      ..shader = gradient.createShader(
        Rect.fromLTWH(centerX - 4, 0, 8, size.height * progress),
      )
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    // 绘制主时间线
    final linePaint = Paint()
      ..shader = gradient.createShader(
        Rect.fromLTWH(centerX - 1.5, 0, 3, size.height * progress),
      )
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    // 绘制发光背景线
    canvas.drawLine(
      Offset(centerX, 0),
      Offset(centerX, size.height * progress),
      glowPaint..strokeWidth = 8,
    );

    // 绘制主线条
    canvas.drawLine(
      Offset(centerX, 0),
      Offset(centerX, size.height * progress),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant TimelinePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.nodeRadius != nodeRadius;
  }
}

/// 带动画的时间线组件
class AnimatedTimeline extends StatefulWidget {
  final double height;
  final int nodeCount;
  final List<double> nodePositions;
  final Widget child;

  const AnimatedTimeline({
    super.key,
    required this.height,
    required this.nodeCount,
    required this.nodePositions,
    required this.child,
  });

  @override
  State<AnimatedTimeline> createState() => _AnimatedTimelineState();
}

class _AnimatedTimelineState extends State<AnimatedTimeline>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: TimelinePainter(
            progress: _controller.value,
          ),
          size: Size(40, widget.height),
          child: widget.child,
        );
      },
    );
  }
}

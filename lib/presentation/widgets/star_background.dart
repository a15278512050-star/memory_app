import 'dart:math';
import 'package:flutter/material.dart';
import 'package:memory_app/core/theme/app_colors.dart';

/// 星空背景组件 - 使用 CustomPaint 优化性能
class StarBackground extends StatefulWidget {
  final int starCount;
  final Widget? child;

  const StarBackground({
    super.key,
    this.starCount = 100,
    this.child,
  });

  @override
  State<StarBackground> createState() => _StarBackgroundState();
}

class _StarBackgroundState extends State<StarBackground>
    with TickerProviderStateMixin {
  late List<Star> _stars;
  late AnimationController _twinkleController;

  @override
  void initState() {
    super.initState();
    _stars = List.generate(widget.starCount, (_) => Star.random());
    _twinkleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _twinkleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.backgroundGradient,
      ),
      child: Stack(
        children: [
          // 使用 CustomPaint 批量绘制星星，提高性能
          AnimatedBuilder(
            animation: _twinkleController,
            builder: (context, child) {
              return CustomPaint(
                size: Size.infinite,
                painter: StarPainter(
                  stars: _stars,
                  animationValue: _twinkleController.value,
                ),
              );
            },
          ),
          // 内容层
          if (widget.child != null) widget.child!,
        ],
      ),
    );
  }
}

/// 星星绘制器 - 使用 CustomPaint 批量绘制
class StarPainter extends CustomPainter {
  final List<Star> stars;
  final double animationValue;

  StarPainter({
    required this.stars,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final star in stars) {
      final twinkle = sin(
        (animationValue * 2 * pi * star.twinkleSpeed) + star.phase,
      );
      final opacity = 0.3 + (twinkle + 1) * 0.35;

      final paint = Paint()
        ..color = Colors.white.withOpacity(opacity)
        ..style = PaintingStyle.fill;

      // 绘制星星本体
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.size / 2,
        paint,
      );

      // 绘制星星光晕
      final glowPaint = Paint()
        ..color = Colors.white.withOpacity(opacity * 0.3)
        ..style = PaintingStyle.fill
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, star.size);

      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.size,
        glowPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant StarPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

/// 星星数据类
class Star {
  final double x; // 0-1 横向位置
  final double y; // 0-1 纵向位置
  final double size; // 星星大小
  final double twinkleSpeed; // 闪烁速度
  final double phase; // 初始相位

  Star({
    required this.x,
    required this.y,
    required this.size,
    required this.twinkleSpeed,
    required this.phase,
  });

  factory Star.random() {
    final random = Random();
    return Star(
      x: random.nextDouble(),
      y: random.nextDouble(),
      size: 1 + random.nextDouble() * 3,
      twinkleSpeed: 0.5 + random.nextDouble() * 1.5,
      phase: random.nextDouble() * 2 * pi,
    );
  }
}

/// 流星组件
class ShootingStar extends StatefulWidget {
  final Duration duration;

  const ShootingStar({
    super.key,
    this.duration = const Duration(milliseconds: 1500),
  });

  @override
  State<ShootingStar> createState() => _ShootingStarState();
}

class _ShootingStarState extends State<ShootingStar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late double _startX;
  late double _startY;
  late double _endX;
  late double _endY;

  @override
  void initState() {
    super.initState();
    _randomizePosition();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _startAnimation();
  }

  void _randomizePosition() {
    final random = Random();
    _startX = random.nextDouble() * 0.8;
    _startY = random.nextDouble() * 0.5;
    _endX = _startX + 0.2 + random.nextDouble() * 0.3;
    _endY = _startY + 0.2 + random.nextDouble() * 0.3;
  }

  void _startAnimation() async {
    while (mounted) {
      await Future.delayed(Duration(seconds: 3 + Random().nextInt(5)));
      if (!mounted) break;
      _randomizePosition();
      await _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final x = _startX + (_endX - _startX) * _animation.value;
        final y = _startY + (_endY - _startY) * _animation.value;
        final opacity = 1 - _animation.value;

        return Positioned(
          left: x * MediaQuery.of(context).size.width,
          top: y * MediaQuery.of(context).size.height,
          child: Opacity(
            opacity: opacity,
            child: Container(
              width: 100,
              height: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                  colors: [
                    Colors.white.withOpacity(0),
                    Colors.white.withOpacity(0.8),
                  ],
                ),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ),
        );
      },
    );
  }
}

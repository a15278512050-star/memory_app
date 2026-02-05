import 'package:flutter/material.dart';
import 'package:memory_app/core/theme/app_colors.dart';

/// 回忆之门组件
/// 双扇门设计，带有出现和打开动画
class MemoryDoor extends StatefulWidget {
  final VoidCallback? onOpenComplete;

  const MemoryDoor({
    super.key,
    this.onOpenComplete,
  });

  @override
  State<MemoryDoor> createState() => MemoryDoorState();
}

class MemoryDoorState extends State<MemoryDoor>
    with TickerProviderStateMixin {
  // 动画控制器
  late AnimationController _appearController;
  late AnimationController _openController;

  // 门出现动画
  late Animation<double> _appearScaleAnimation;
  late Animation<double> _appearOpacityAnimation;

  // 门打开动画
  late Animation<double> _leftDoorRotation;
  late Animation<double> _rightDoorRotation;

  // 动画状态
  bool _isAppearing = false;
  bool _isOpening = false;
  bool _hasAppeared = false;

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    // 门出现动画控制器（600ms - 更慢）
    _appearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    // 门打开动画控制器（800ms - 更慢，让用户看清）
    _openController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // 出现动画 - 缩放
    _appearScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _appearController,
        curve: Curves.easeOutCubic,
      ),
    );

    // 出现动画 - 透明度
    _appearOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _appearController,
        curve: Curves.easeOut,
      ),
    );

    // 左门旋转动画（0 到 -90度）
    _leftDoorRotation = Tween<double>(begin: 0.0, end: -0.5).animate(
      CurvedAnimation(
        parent: _openController,
        curve: Curves.easeInOutCubic,
      ),
    );

    // 右门旋转动画（0 到 90度）
    _rightDoorRotation = Tween<double>(begin: 0.0, end: 0.5).animate(
      CurvedAnimation(
        parent: _openController,
        curve: Curves.easeInOutCubic,
      ),
    );

    // 监听打开动画完成
    _openController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onOpenComplete?.call();
      }
    });
  }

  @override
  void dispose() {
    _appearController.dispose();
    _openController.dispose();
    super.dispose();
  }

  /// 触发门出现动画
  void appear() {
    if (_hasAppeared || _isAppearing) return;
    
    setState(() {
      _isAppearing = true;
    });
    
    _appearController.forward().then((_) {
      setState(() {
        _isAppearing = false;
        _hasAppeared = true;
      });
    });
  }

  /// 触发门打开动画
  void open() {
    if (!_hasAppeared || _isOpening || _openController.isCompleted) return;
    
    setState(() {
      _isOpening = true;
    });
    
    _openController.forward();
  }

  /// 重置门状态
  void reset() {
    _appearController.reset();
    _openController.reset();
    setState(() {
      _isAppearing = false;
      _isOpening = false;
      _hasAppeared = false;
    });
  }

  /// 公共getter：门是否已出现
  bool get hasAppeared => _hasAppeared;

  /// 公共getter：门是否已打开
  bool get isOpen => _openController.isCompleted;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _appearController,
        _openController,
      ]),
      builder: (context, child) {
        return Opacity(
          opacity: _appearOpacityAnimation.value,
          child: Transform.scale(
            scale: _appearScaleAnimation.value,
            child: _buildDoorFrame(),
          ),
        );
      },
    );
  }

  /// 构建门框
  Widget _buildDoorFrame() {
    return Container(
      width: 320,
      height: 420,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.starryPurple.withValues(alpha: 0.8),
            AppColors.starryPurple.withValues(alpha: 0.4),
          ],
        ),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: AppColors.starryPurple.withValues(alpha: 0.5),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
        border: Border.all(
          color: AppColors.starryPurple.withValues(alpha: 0.9),
          width: 3,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: Stack(
          children: [
            // 门内背景（星空效果）
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.darkSurface.withValues(alpha: 0.9),
                    AppColors.darkSurfaceVariant.withValues(alpha: 0.9),
                  ],
                ),
              ),
            ),

            // 左门
            _buildLeftDoor(),

            // 右门
            _buildRightDoor(),

            // 中央装饰线
            Center(
              child: Container(
                width: 2,
                height: 360,
                color: AppColors.starryPurple.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建左门
  Widget _buildLeftDoor() {
    return Positioned(
      left: 0,
      top: 0,
      bottom: 0,
      width: 157,
      child: Transform(
        alignment: Alignment.centerLeft,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001) // 透视效果
          ..rotateY(_leftDoorRotation.value * 3.14159),
        child: _buildDoorPanel(isLeft: true),
      ),
    );
  }

  /// 构建右门
  Widget _buildRightDoor() {
    return Positioned(
      right: 0,
      top: 0,
      bottom: 0,
      width: 157,
      child: Transform(
        alignment: Alignment.centerRight,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001) // 透视效果
          ..rotateY(_rightDoorRotation.value * 3.14159),
        child: _buildDoorPanel(isLeft: false),
      ),
    );
  }

  /// 构建门板
  Widget _buildDoorPanel({required bool isLeft}) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: isLeft ? Alignment.centerLeft : Alignment.centerRight,
          end: isLeft ? Alignment.centerRight : Alignment.centerLeft,
          colors: [
            AppColors.starryPurple.withValues(alpha: 0.7),
            AppColors.starryPurple.withValues(alpha: 0.3),
          ],
        ),
        border: Border(
          right: isLeft
              ? BorderSide(
                  color: AppColors.starryPurple.withValues(alpha: 0.5),
                  width: 1,
                )
              : BorderSide.none,
          left: !isLeft
              ? BorderSide(
                  color: AppColors.starryPurple.withValues(alpha: 0.5),
                  width: 1,
                )
              : BorderSide.none,
        ),
      ),
      child: Stack(
        children: [
          // 门板装饰纹理
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.1),
                  Colors.transparent,
                ],
              ),
            ),
          ),

          // 门把手
          Positioned(
            right: isLeft ? 20 : null,
            left: !isLeft ? 20 : null,
            top: 180,
            child: _buildDoorHandle(),
          ),

          // 门板上的装饰图案
          Center(
            child: Icon(
              isLeft ? Icons.arrow_back_ios : Icons.arrow_forward_ios,
              color: Colors.white.withValues(alpha: 0.3),
              size: 36,
            ),
          ),
        ],
      ),
    );
  }

  /// 构建门把手
  Widget _buildDoorHandle() {
    return Container(
      width: 24,
      height: 60,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.amberWarmth.withValues(alpha: 0.9),
            AppColors.amberWarmth.withValues(alpha: 0.6),
          ],
        ),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: AppColors.amberWarmth.withValues(alpha: 0.5),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
    );
  }
}

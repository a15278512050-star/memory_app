import 'package:flutter/material.dart';
import 'package:memory_app/presentation/widgets/timeline/memory_door.dart';

/// 回忆之门动画遮罩层
/// 管理门的显示、交互和回调
class MemoryDoorOverlay extends StatefulWidget {
  final VoidCallback? onDismiss;
  final VoidCallback? onOpenComplete;

  const MemoryDoorOverlay({
    super.key,
    this.onDismiss,
    this.onOpenComplete,
  });

  @override
  State<MemoryDoorOverlay> createState() => MemoryDoorOverlayState();
}

class MemoryDoorOverlayState extends State<MemoryDoorOverlay> {
  final GlobalKey<MemoryDoorState> _doorKey = GlobalKey<MemoryDoorState>();
  bool _isVisible = false;
  bool _isOpening = false;

  /// 显示门动画
  void showDoor() {
    if (_isVisible) return;

    setState(() {
      _isVisible = true;
    });

    // 延迟触发出现动画，确保widget已构建
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _doorKey.currentState?.appear();
    });
  }

  /// 隐藏门动画
  void hideDoor() {
    if (!_isVisible) return;

    setState(() {
      _isVisible = false;
      _isOpening = false;
    });

    _doorKey.currentState?.reset();
    widget.onDismiss?.call();
  }

  /// 处理点击事件
  void _handleTap() {
    final doorState = _doorKey.currentState;
    if (doorState == null) return;

    // 如果门还没出现，不处理
    if (!doorState.hasAppeared) return;

    // 如果正在打开，不处理
    if (_isOpening) return;

    // 如果门已经打开，触发回调
    if (doorState.isOpen) {
      _onOpenComplete();
      return;
    }

    // 触发门打开动画
    setState(() {
      _isOpening = true;
    });
    doorState.open();
  }

  /// 门打开完成回调
  void _onOpenComplete() {
    // 延迟回调，让用户看到门完全打开的效果
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        hideDoor();
        widget.onOpenComplete?.call();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible) return const SizedBox.shrink();

    return GestureDetector(
      onTap: _handleTap,
      child: Container(
        color: Colors.black.withValues(alpha: 0.7),
        child: Center(
          child: MemoryDoor(
            key: _doorKey,
            onOpenComplete: _onOpenComplete,
          ),
        ),
      ),
    );
  }
}

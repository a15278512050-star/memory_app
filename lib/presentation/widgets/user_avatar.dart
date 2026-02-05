import 'package:flutter/material.dart';
import 'package:memory_app/core/theme/app_colors.dart';

/// 用户头像组件
class UserAvatar extends StatelessWidget {
  final double size;
  final String? nickname;
  final VoidCallback? onTap;

  const UserAvatar({
    super.key,
    this.size = 80,
    this.nickname,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.starryPurple,
              AppColors.deepOcean,
            ],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.starryPurple.withValues(alpha: 0.4),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
          border: Border.all(
            color: const Color(0x4DFFFFFF),
            width: 2,
          ),
        ),
        child: Center(
          child: Text(
            _getInitial(),
            style: TextStyle(
              fontSize: size * 0.4,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  String _getInitial() {
    if (nickname == null || nickname!.isEmpty) return '?';
    return nickname![0].toUpperCase();
  }
}

/// 可编辑头像组件
class EditableAvatar extends StatefulWidget {
  final double size;
  final String? nickname;
  final Function(String)? onNicknameChanged;

  const EditableAvatar({
    super.key,
    this.size = 80,
    this.nickname,
    this.onNicknameChanged,
  });

  @override
  State<EditableAvatar> createState() => _EditableAvatarState();
}

class _EditableAvatarState extends State<EditableAvatar>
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
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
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
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Stack(
              children: [
                UserAvatar(
                  size: widget.size,
                  nickname: widget.nickname,
                ),
                if (_isHovered)
                  Container(
                    width: widget.size,
                    height: widget.size,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.4),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

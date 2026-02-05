import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/presentation/widgets/glass_container.dart';
import 'package:memory_app/presentation/widgets/star_background.dart';
import 'package:memory_app/presentation/widgets/user_avatar.dart';
import 'package:memory_app/services/storage_service.dart';

/// 首页
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  late String _nickname;
  bool _isEditingNickname = false;
  final TextEditingController _nicknameController = TextEditingController();

  // 动画控制器
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late List<Animation<Offset>> _slideAnimations;

  @override
  void initState() {
    super.initState();
    // 加载保存的昵称
    _nickname = StorageService().getNickname();

    // 初始化动画控制器
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    // 卡片滑入动画
    _slideAnimations = List.generate(3, (index) {
      return Tween<Offset>(
        begin: const Offset(0, 0.5),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _slideController,
          curve: Interval(
            index * 0.15,
            0.6 + index * 0.15,
            curve: Curves.easeOutCubic,
          ),
        ),
      );
    });

    // 启动动画
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _startEditingNickname() {
    setState(() {
      _isEditingNickname = true;
      _nicknameController.text = _nickname;
    });
  }

  Future<void> _saveNickname() async {
    final newNickname = _nicknameController.text.trim();
    if (newNickname.isNotEmpty && newNickname != _nickname) {
      final success = await StorageService().saveNickname(newNickname);
      if (success) {
        setState(() {
          _nickname = newNickname;
          _isEditingNickname = false;
        });
      }
    } else {
      setState(() {
        _isEditingNickname = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StarBackground(
        starCount: 80,
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // 顶部用户信息区域
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeController,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // 用户头像
                        UserAvatar(
                          size: 100,
                          nickname: _nickname,
                        ),
                        const SizedBox(height: 24),

                        // 问候语
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'HI, I\'M ',
                              style: AppTextStyles.displaySmall.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                            if (_isEditingNickname)
                              SizedBox(
                                width: 200,
                                child: TextField(
                                  controller: _nicknameController,
                                  autofocus: true,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.displaySmall.copyWith(
                                    color: AppColors.starryPurple,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    hintText: '输入昵称',
                                    hintStyle:
                                        AppTextStyles.displaySmall.copyWith(
                                      color: AppColors.textTertiary,
                                    ),
                                  ),
                                  onSubmitted: (_) => _saveNickname(),
                                  onTapOutside: (_) => _saveNickname(),
                                ),
                              )
                            else
                              GestureDetector(
                                onTap: _startEditingNickname,
                                child: Row(
                                  children: [
                                    Text(
                                      _nickname.toUpperCase(),
                                      style:
                                          AppTextStyles.displaySmall.copyWith(
                                        color: AppColors.starryPurple,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.edit,
                                      color: AppColors.textTertiary,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // 引言
                        Text(
                          '"欲语未语时最真，将见未见时最念"',
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: AppColors.textSecondary,
                            fontStyle: FontStyle.italic,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 三个入口卡片
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // 前尘拾忆
                    SlideTransition(
                      position: _slideAnimations[0],
                      child: FadeTransition(
                        opacity: _fadeController,
                        child: _buildEntryCard(
                          title: '前尘拾忆',
                          subtitle: '记录时光流转中的珍贵回忆',
                          icon: Icons.access_time,
                          gradient: AppColors.starryGradient,
                          onTap: () => context.push('/timeline'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 镜花缘忆
                    SlideTransition(
                      position: _slideAnimations[1],
                      child: FadeTransition(
                        opacity: _fadeController,
                        child: _buildEntryCard(
                          title: '镜花缘忆',
                          subtitle: '收藏世间美好的瞬间',
                          icon: Icons.collections,
                          gradient: AppColors.oceanGradient,
                          onTap: () => context.push('/collections'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 悟道随笔
                    SlideTransition(
                      position: _slideAnimations[2],
                      child: FadeTransition(
                        opacity: _fadeController,
                        child: _buildEntryCard(
                          title: '悟道随笔',
                          subtitle: '构建属于你的知识图谱',
                          icon: Icons.menu_book,
                          gradient: AppColors.warmGradient,
                          onTap: () => context.push('/notebooks'),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),

              // 底部留白
              const SliverPadding(
                padding: EdgeInsets.only(bottom: 40),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEntryCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Gradient gradient,
    required VoidCallback onTap,
  }) {
    return _AnimatedEntryCard(
      title: title,
      subtitle: subtitle,
      icon: icon,
      gradient: gradient,
      onTap: onTap,
    );
  }
}

/// 带动画的入口卡片
class _AnimatedEntryCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Gradient gradient;
  final VoidCallback onTap;

  const _AnimatedEntryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  State<_AnimatedEntryCard> createState() => _AnimatedEntryCardState();
}

class _AnimatedEntryCardState extends State<_AnimatedEntryCard>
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
              child: GradientGlassCard(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    widget.gradient.colors.first
                        .withValues(alpha: _isHovered ? 0.3 : 0.2),
                    widget.gradient.colors.last
                        .withValues(alpha: _isHovered ? 0.2 : 0.1),
                  ],
                ),
                child: Row(
                  children: [
                    // 图标
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: widget.gradient,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: _isHovered
                            ? [
                                BoxShadow(
                                  color: widget.gradient.colors.first
                                      .withValues(alpha: 0.4),
                                  blurRadius: 12,
                                  spreadRadius: 2,
                                ),
                              ]
                            : null,
                      ),
                      child: Icon(
                        widget.icon,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // 文字
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: AppTextStyles.headlineSmall.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.subtitle,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // 箭头
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      transform: Matrix4.translationValues(
                        _isHovered ? 4 : 0,
                        0,
                        0,
                      ),
                      child: Icon(
                        Icons.arrow_forward_ios,
                        color: _isHovered
                            ? AppColors.textPrimary
                            : AppColors.textTertiary,
                        size: 20,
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

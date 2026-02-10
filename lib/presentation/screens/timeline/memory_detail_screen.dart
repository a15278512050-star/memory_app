import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/data/models/memory_model.dart';
import 'package:memory_app/data/repositories/memory_repository.dart';
import 'package:memory_app/presentation/widgets/star_background.dart';

/// 回忆详情页面
class MemoryDetailScreen extends StatefulWidget {
  final String memoryId;

  const MemoryDetailScreen({
    super.key,
    required this.memoryId,
  });

  @override
  State<MemoryDetailScreen> createState() => _MemoryDetailScreenState();
}

class _MemoryDetailScreenState extends State<MemoryDetailScreen> {
  final MemoryRepository _repository = MemoryRepository();
  Memory? _memory;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMemory();
  }

  Future<void> _loadMemory() async {
    setState(() => _isLoading = true);
    _memory = await _repository.getMemoryById(widget.memoryId);
    setState(() => _isLoading = false);
  }

  void _editMemory() {
    context.push('/timeline/edit/${widget.memoryId}');
  }

  Future<void> _deleteMemory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: Text(
          '确认删除',
          style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
        ),
        content: Text(
          '确定要删除这条回忆吗？此操作不可恢复。',
          style:
              AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              '取消',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _repository.deleteMemory(widget.memoryId);
      if (mounted) {
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StarBackground(
        starCount: 50,
        child: SafeArea(
          child: _isLoading
              ? const Center(
                  child:
                      CircularProgressIndicator(color: AppColors.starryPurple),
                )
              : _memory == null
                  ? _buildNotFound()
                  : _buildDetail(),
        ),
      ),
    );
  }

  Widget _buildNotFound() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: AppColors.textDisabled,
          ),
          const SizedBox(height: 16),
          Text(
            '回忆未找到',
            style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'ID: ${widget.memoryId}',
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.starryPurple,
              foregroundColor: Colors.white,
            ),
            child: const Text('返回'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetail() {
    final color = AppColors.getThemeColor(_memory!.colorIndex);

    return CustomScrollView(
      slivers: [
        // 顶部导航栏
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                const Spacer(),
                IconButton(
                  onPressed: _editMemory,
                  icon: const Icon(Icons.edit, color: Colors.white),
                ),
                IconButton(
                  onPressed: _deleteMemory,
                  icon: const Icon(Icons.delete, color: Colors.red),
                ),
              ],
            ),
          ),
        ),

        // 内容区域
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 日期标签
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: color.withValues(alpha: 0.5)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: color,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _formatDate(_memory!.memoryDate),
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: color,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_memory!.isFavorite) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.favorite, color: Colors.red, size: 20),
                    ],
                  ],
                ),
                const SizedBox(height: 20),

                // 标题
                Text(
                  _memory!.title,
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // 内容
                if (_memory!.content != null &&
                    _memory!.content!.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.glassWhite.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: Text(
                      _memory!.content!,
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: AppColors.textPrimary,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // 图片
                if (_memory!.imagePaths.isNotEmpty) ...[
                  Text(
                    '图片',
                    style: AppTextStyles.headlineSmall
                        .copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 200,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _memory!.imagePaths.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: _buildImage(_memory!.imagePaths[index]),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // 视频
                if (_memory!.videoPath != null) ...[
                  Text(
                    '视频',
                    style: AppTextStyles.headlineSmall
                        .copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: AppColors.darkSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.videocam,
                        size: 48,
                        color: AppColors.textDisabled,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // 深入思考
                if (_memory!.feeling != null ||
                    _memory!.gain != null ||
                    _memory!.message != null) ...[
                  Text(
                    '深入思考',
                    style: AppTextStyles.headlineSmall
                        .copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  if (_memory!.feeling != null) ...[
                    _buildQuestionCard('当时的感受如何？', _memory!.feeling!),
                    const SizedBox(height: 12),
                  ],
                  if (_memory!.gain != null) ...[
                    _buildQuestionCard('有什么收获？', _memory!.gain!),
                    const SizedBox(height: 12),
                  ],
                  if (_memory!.message != null) ...[
                    _buildQuestionCard('想对未来的自己说什么？', _memory!.message!),
                  ],
                ],

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImage(String path) {
    if (path.startsWith('data:image')) {
      return Image.memory(
        base64Decode(path.split(',')[1]),
        fit: BoxFit.cover,
        width: 200,
      );
    } else if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        width: 200,
      );
    } else if (!kIsWeb) {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        width: 200,
      );
    }
    return Container(
      width: 200,
      color: AppColors.darkSurface,
      child: const Icon(Icons.image, color: AppColors.textDisabled),
    );
  }

  Widget _buildQuestionCard(String question, String answer) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.glassWhite.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            answer,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}年${date.month}月${date.day}日';
  }
}

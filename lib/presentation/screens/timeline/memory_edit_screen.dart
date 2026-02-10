import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/data/models/memory_model.dart';
import 'package:memory_app/data/repositories/memory_repository.dart';
import 'package:memory_app/presentation/widgets/star_background.dart';
import 'package:memory_app/presentation/widgets/timeline/time_picker_widget.dart';
import 'package:memory_app/presentation/widgets/timeline/color_picker_widget.dart';
import 'package:memory_app/presentation/widgets/timeline/media_picker_widget.dart';

/// 编辑回忆页面
class MemoryEditScreen extends StatefulWidget {
  final String? memoryId;

  const MemoryEditScreen({
    super.key,
    this.memoryId,
  });

  @override
  State<MemoryEditScreen> createState() => _MemoryEditScreenState();
}

class _MemoryEditScreenState extends State<MemoryEditScreen> {
  final MemoryRepository _repository = MemoryRepository();
  final _formKey = GlobalKey<FormState>();

  // 表单控制器
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _feelingController = TextEditingController();
  final _harvestController = TextEditingController();
  final _messageController = TextEditingController();

  // 表单数据
  DateTime? _selectedDateTime;
  int _selectedColorIndex = 0;
  List<String> _mediaPaths = [];
  bool _isLoading = false;
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.memoryId != null;
    if (_isEditMode) {
      _loadMemory();
    } else {
      // 新建模式，默认当前时间
      _selectedDateTime = DateTime.now();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _feelingController.dispose();
    _harvestController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadMemory() async {
    setState(() => _isLoading = true);

    final memory = await _repository.getMemoryById(widget.memoryId!);
    if (memory != null) {
      setState(() {
        _titleController.text = memory.title;
        _contentController.text = memory.content ?? '';
        _selectedDateTime = memory.memoryDate;
        _selectedColorIndex = memory.colorIndex;
        _mediaPaths = [
          ...memory.imagePaths,
          if (memory.videoPath != null) memory.videoPath!
        ];
        _feelingController.text = memory.feeling ?? '';
        _harvestController.text = memory.gain ?? '';
        _messageController.text = memory.message ?? '';
      });
    }

    setState(() => _isLoading = false);
  }

  Future<void> _saveMemory() async {
    // 验证必填字段
    if (_selectedDateTime == null) {
      _showError('请选择时间');
      return;
    }

    if (_titleController.text.trim().isEmpty) {
      _showError('请输入标题');
      return;
    }

    setState(() => _isLoading = true);

    final memory = Memory(
      id: widget.memoryId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      memoryDate: _selectedDateTime!,
      colorIndex: _selectedColorIndex,
      imagePaths: _mediaPaths.where((p) => !_isVideoPath(p)).toList(),
      videoPath: _mediaPaths
              .firstWhere(
                (p) => _isVideoPath(p),
                orElse: () => '',
              )
              .isNotEmpty
          ? _mediaPaths.firstWhere((p) => _isVideoPath(p))
          : null,
      feeling: _feelingController.text.trim(),
      gain: _harvestController.text.trim(),
      message: _messageController.text.trim(),
    );

    if (_isEditMode) {
      await _repository.updateMemory(memory);
    } else {
      await _repository.insertMemory(memory);
    }

    setState(() => _isLoading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditMode ? '回忆已更新' : '回忆已保存'),
          backgroundColor: AppColors.starryPurple,
        ),
      );
      context.pop();
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StarBackground(
        starCount: 40,
        child: SafeArea(
          child: Column(
            children: [
              // 顶部导航
              _buildAppBar(),

              // 表单内容
              Expanded(
                child: _isLoading && _isEditMode
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.starryPurple,
                        ),
                      )
                    : _buildForm(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(
              Icons.arrow_back,
              color: AppColors.textPrimary,
            ),
          ),
          Expanded(
            child: Text(
              _isEditMode ? '编辑回忆' : '新建回忆',
              style: AppTextStyles.headlineMedium.copyWith(
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // 保存按钮
          _isLoading
              ? const SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.starryPurple,
                      ),
                    ),
                  ),
                )
              : IconButton(
                  onPressed: _saveMemory,
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: AppColors.starryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.save,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 时间选择器
            TimePickerWidget(
              selectedDateTime: _selectedDateTime,
              onDateTimeChanged: (dateTime) {
                setState(() {
                  _selectedDateTime = dateTime;
                });
              },
            ),
            const SizedBox(height: 24),

            // 颜色选择器
            ColorPickerWidget(
              selectedColorIndex: _selectedColorIndex,
              onColorChanged: (index) {
                setState(() {
                  _selectedColorIndex = index;
                });
              },
            ),
            const SizedBox(height: 24),

            // 标题输入
            _buildTextField(
              controller: _titleController,
              hintText: '标题',
              maxLines: 1,
            ),
            const SizedBox(height: 16),

            // 内容输入
            _buildTextField(
              controller: _contentController,
              hintText: '回忆内容...',
              maxLines: 5,
            ),
            const SizedBox(height: 24),

            // 媒体选择器
            MediaPickerWidget(
              mediaPaths: _mediaPaths,
              onMediaChanged: (paths) {
                setState(() {
                  _mediaPaths = paths;
                });
              },
            ),
            const SizedBox(height: 24),

            // 分隔线
            const Divider(
              color: AppColors.glassBorder,
              height: 32,
            ),

            // 附加问题
            Text(
              '深入思考',
              style: AppTextStyles.headlineSmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            // 问题1：感受
            _buildQuestionField(
              controller: _feelingController,
              question: '当时的感受如何？',
            ),
            const SizedBox(height: 16),

            // 问题2：收获
            _buildQuestionField(
              controller: _harvestController,
              question: '有什么收获？',
            ),
            const SizedBox(height: 16),

            // 问题3：寄语
            _buildQuestionField(
              controller: _messageController,
              question: '想对未来的自己说什么？',
            ),
            const SizedBox(height: 32),

            // 保存按钮
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveMemory,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.starryPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isEditMode ? '保存修改' : '保存回忆',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.glassWhite.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.glassBorder,
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        style: AppTextStyles.bodyLarge.copyWith(
          color: AppColors.textPrimary,
        ),
        maxLines: maxLines,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: AppTextStyles.bodyLarge.copyWith(
            color: AppColors.textDisabled,
          ),
          contentPadding: const EdgeInsets.all(16),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildQuestionField({
    required TextEditingController controller,
    required String question,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.glassWhite.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.glassBorder,
              width: 1,
            ),
          ),
          child: TextField(
            controller: controller,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textPrimary,
            ),
            maxLines: 3,
            decoration: InputDecoration(
              hintText: '写下你的想法...',
              hintStyle: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textDisabled,
              ),
              contentPadding: const EdgeInsets.all(16),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  /// 判断路径是否为视频文件
  bool _isVideoPath(String path) {
    final videoExtensions = ['.mp4', '.mov', '.avi', '.mkv', '.flv', '.wmv'];
    final lowerPath = path.toLowerCase();
    return videoExtensions.any((ext) => lowerPath.endsWith(ext));
  }
}

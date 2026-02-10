import 'package:flutter/material.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';

/// 想法输入组件
/// 可折叠的底部输入框
class ThoughtInput extends StatefulWidget {
  final String? initialThought;
  final ValueChanged<String>? onThoughtChanged;
  final VoidCallback? onSave;

  const ThoughtInput({
    super.key,
    this.initialThought,
    this.onThoughtChanged,
    this.onSave,
  });

  @override
  State<ThoughtInput> createState() => _ThoughtInputState();
}

class _ThoughtInputState extends State<ThoughtInput> {
  late TextEditingController _controller;
  bool _isExpanded = false;
  bool _hasUnsavedChanges = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialThought);
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant ThoughtInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialThought != oldWidget.initialThought &&
        widget.initialThought != _controller.text) {
      _controller.text = widget.initialThought ?? '';
      _hasUnsavedChanges = false;
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {
      _hasUnsavedChanges = _controller.text != (widget.initialThought ?? '');
    });
    widget.onThoughtChanged?.call(_controller.text);
  }

  void _toggleExpand() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  void _saveThought() {
    widget.onSave?.call();
    setState(() {
      _hasUnsavedChanges = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('想法已保存'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        // ignore: deprecated_member_use
        color: AppColors.darkSurface,
        border: Border(
          top: BorderSide(
            color: AppColors.glassBorder,
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 拖动指示器和标题栏
            GestureDetector(
              onTap: _toggleExpand,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    // 拖动指示器
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.glassWhite.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // 标题
                    Text(
                      '我的想法',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),

                    const Spacer(),

                    // 未保存提示
                    if (_hasUnsavedChanges)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.amberWarmth,
                          shape: BoxShape.circle,
                        ),
                      ),

                    const SizedBox(width: 8),

                    // 展开/收起图标
                    AnimatedRotation(
                      turns: _isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(
                        Icons.keyboard_arrow_up,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 输入区域
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: _isExpanded ? 120 : 0,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _controller,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.textPrimary,
                    ),
                    maxLines: null,
                    decoration: InputDecoration(
                      hintText: '写下你的想法...',
                      hintStyle: AppTextStyles.bodyLarge.copyWith(
                        color: AppColors.textDisabled,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ),
            ),

            // 底部工具栏
            if (_isExpanded)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // 字数统计
                    Text(
                      '${_controller.text.length} 字',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),

                    const Spacer(),

                    // 保存按钮
                    ElevatedButton.icon(
                      onPressed: _hasUnsavedChanges ? _saveThought : null,
                      icon: const Icon(Icons.save, size: 18),
                      label: const Text('保存'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.deepOcean,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            AppColors.deepOcean.withValues(alpha: 0.3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

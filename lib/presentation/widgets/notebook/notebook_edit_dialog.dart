import 'package:flutter/material.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/data/models/notebook_model.dart';
import 'package:memory_app/presentation/widgets/notebook/book_cover_picker.dart';

/// 笔记本编辑对话框
/// 用于创建或编辑笔记本
class NotebookEditDialog extends StatefulWidget {
  final Notebook? notebook;
  final Function(String title, String? description, int colorIndex,
      String? coverImagePath)? onSave;

  const NotebookEditDialog({
    super.key,
    this.notebook,
    this.onSave,
  });

  @override
  State<NotebookEditDialog> createState() => _NotebookEditDialogState();
}

class _NotebookEditDialogState extends State<NotebookEditDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late int _selectedColorIndex;
  String? _customCoverPath;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.notebook?.title ?? '');
    _descriptionController = TextEditingController(
      text: widget.notebook?.description ?? '',
    );
    _selectedColorIndex = widget.notebook?.colorIndex ?? 0;
    _customCoverPath = widget.notebook?.coverImagePath;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _save() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入笔记本名称')),
      );
      return;
    }

    widget.onSave?.call(
      _titleController.text.trim(),
      _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      _selectedColorIndex,
      _customCoverPath,
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.notebook != null;

    return Dialog(
      backgroundColor: AppColors.darkSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题
            Text(
              isEditing ? '编辑笔记本' : '新建笔记本',
              style: AppTextStyles.headlineSmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),

            // 笔记本名称
            TextField(
              controller: _titleController,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                labelText: '笔记本名称',
                labelStyle: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                hintText: '输入笔记本名称',
                hintStyle: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textDisabled,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.glassBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.glassBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.deepOcean),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 笔记本描述
            TextField(
              controller: _descriptionController,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textPrimary,
              ),
              maxLines: 3,
              decoration: InputDecoration(
                labelText: '简介（可选）',
                labelStyle: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                hintText: '输入笔记本简介',
                hintStyle: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textDisabled,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.glassBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.glassBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.deepOcean),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 封面颜色选择
            BookCoverPicker(
              selectedIndex: _selectedColorIndex,
              customCoverPath: _customCoverPath,
              onColorSelected: (index) {
                setState(() {
                  _selectedColorIndex = index;
                });
              },
              onCustomCoverSelected: (path) {
                setState(() {
                  _customCoverPath = path;
                });
              },
            ),
            const SizedBox(height: 24),

            // 按钮
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      side: const BorderSide(color: AppColors.glassBorder),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('取消'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepOcean,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(isEditing ? '保存' : '创建'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

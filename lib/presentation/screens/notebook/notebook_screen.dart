import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/data/models/notebook_model.dart';
import 'package:memory_app/data/repositories/notebook_repository.dart';
import 'package:memory_app/presentation/widgets/star_background.dart';
import 'package:memory_app/presentation/widgets/notebook/bookshelf_view.dart';
import 'package:memory_app/presentation/widgets/notebook/notebook_edit_dialog.dart';

/// 笔记本页面 - 悟道随笔（书架风格）
class NotebookScreen extends StatefulWidget {
  const NotebookScreen({super.key});

  @override
  State<NotebookScreen> createState() => _NotebookScreenState();
}

class _NotebookScreenState extends State<NotebookScreen> {
  final NotebookRepository _repository = NotebookRepository();
  List<Notebook> _notebooks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotebooks();
  }

  Future<void> _loadNotebooks() async {
    setState(() => _isLoading = true);
    _notebooks = await _repository.getAllNotebooks();
    setState(() => _isLoading = false);
  }

  void _showEditDialog({Notebook? notebook}) {
    showDialog(
      context: context,
      builder: (context) => NotebookEditDialog(
        notebook: notebook,
        onSave: (title, description, colorIndex, coverImagePath) async {
          if (notebook != null) {
            // 更新现有笔记本
            final updated = notebook.copyWith(
              title: title,
              description: description,
              colorIndex: colorIndex,
              coverImagePath: coverImagePath,
            );
            await _repository.updateNotebook(updated);
          } else {
            // 创建新笔记本
            final newNotebook = Notebook.create(
              title: title,
              description: description,
              colorIndex: colorIndex,
              coverImagePath: coverImagePath,
            );
            await _repository.insertNotebook(newNotebook);
          }
          _loadNotebooks();
        },
      ),
    );
  }

  void _openNotebook(Notebook notebook) {
    context.push('/notebook/${notebook.id}');
  }

  /// 显示删除确认对话框
  Future<void> _showDeleteConfirmDialog(Notebook notebook) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: Text(
          '确认删除',
          style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
        ),
        content: Text(
          '确定要删除笔记本"${notebook.title}"吗？\n此操作不可恢复。',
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
      await _repository.deleteNotebook(notebook.id);
      _loadNotebooks();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('笔记本已删除'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StarBackground(
        starCount: 40,
        child: SafeArea(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.deepOcean),
                )
              : _notebooks.isEmpty
                  ? EmptyBookshelf(
                      onAddNotebook: () => _showEditDialog(),
                    )
                  : BookshelfView(
                      notebooks: _notebooks,
                      onAddNotebook: () => _showEditDialog(),
                      onNotebookTap: _openNotebook,
                      onNotebookEdit: (notebook) =>
                          _showEditDialog(notebook: notebook),
                      onNotebookDelete: (notebook) =>
                          _showDeleteConfirmDialog(notebook),
                    ),
        ),
      ),
    );
  }
}

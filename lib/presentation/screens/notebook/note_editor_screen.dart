import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/data/models/notebook_model.dart';
import 'package:memory_app/data/repositories/notebook_repository.dart';
import 'package:memory_app/presentation/widgets/star_background.dart';
import 'package:memory_app/presentation/widgets/timeline/timeline_node.dart';

/// 笔记编辑页面
class NoteEditorScreen extends StatefulWidget {
  final String notebookId;
  final String? noteId;

  const NoteEditorScreen({
    super.key,
    required this.notebookId,
    this.noteId,
  });

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final NotebookRepository _repository = NotebookRepository();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _tagController = TextEditingController();

  Notebook? _notebook;
  Note? _note;
  List<String> _tags = [];
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    _notebook = await _repository.getNotebookById(widget.notebookId);

    if (widget.noteId != null && widget.noteId != 'new') {
      _note = await _repository.getNoteById(widget.noteId!);
      if (_note != null) {
        _titleController.text = _note!.title;
        _contentController.text = _note!.content ?? '';
        _tags = List.from(_note!.tags);
      }
    }

    setState(() => _isLoading = false);
  }

  Future<void> _saveNote() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入标题')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final note = Note.create(
      notebookId: widget.notebookId,
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      tags: _tags,
    );

    if (_note != null) {
      await _repository.updateNote(note.copyWith(id: _note!.id));
    } else {
      await _repository.insertNote(note);
    }

    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('保存成功')),
      );
      context.pop();
    }
  }

  void _addTag() {
    final tag = _tagController.text.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
    }
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = _notebook != null
        ? TimelineNodeColors.getColor(_notebook!.colorIndex)
        : AppColors.amberWarmth;
    final isEditing = _note != null;

    return Scaffold(
      body: StarBackground(
        starCount: 30,
        child: SafeArea(
          child: Column(
            children: [
              // 顶部导航
              Padding(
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
                        isEditing ? '编辑笔记' : '新建笔记',
                        style: AppTextStyles.headlineMedium.copyWith(
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    // 保存按钮
                    _isSaving
                        ? const SizedBox(
                            width: 48,
                            height: 48,
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.amberWarmth,
                                ),
                              ),
                            ),
                          )
                        : IconButton(
                            onPressed: _saveNote,
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    color,
                                    color.withValues(alpha: 0.7),
                                  ],
                                ),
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
              ),

              // 编辑区域
              Expanded(
                child: _isLoading
                    ? Center(
                        child: CircularProgressIndicator(
                          color: color,
                        ),
                      )
                    : _buildEditor(color),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditor(Color color) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题输入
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
              controller: _titleController,
              style: AppTextStyles.headlineSmall.copyWith(
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: '标题',
                hintStyle: AppTextStyles.headlineSmall.copyWith(
                  color: AppColors.textDisabled,
                ),
                contentPadding: const EdgeInsets.all(16),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 标签区域
          _buildTagsSection(),
          const SizedBox(height: 16),

          // 内容输入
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
              controller: _contentController,
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textPrimary,
              ),
              maxLines: null,
              minLines: 10,
              decoration: InputDecoration(
                hintText: '开始写作...',
                hintStyle: AppTextStyles.bodyLarge.copyWith(
                  color: AppColors.textDisabled,
                ),
                contentPadding: const EdgeInsets.all(16),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagsSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.glassWhite.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.glassBorder,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '标签',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._tags.map((tag) => _buildTagChip(tag)),
              _buildAddTagInput(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTagChip(String tag) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.amberWarmth.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            tag,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.amberWarmth,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () => _removeTag(tag),
            child: Icon(
              Icons.close,
              size: 16,
              color: AppColors.amberWarmth.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddTagInput() {
    return SizedBox(
      width: 120,
      child: TextField(
        controller: _tagController,
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: '+ 添加标签',
          hintStyle: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textTertiary,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
            borderSide: BorderSide(
              color: AppColors.glassBorder,
            ),
          ),
          enabledBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
            borderSide: BorderSide(
              color: AppColors.glassBorder,
            ),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
            borderSide: BorderSide(
              color: AppColors.amberWarmth,
            ),
          ),
        ),
        onSubmitted: (_) => _addTag(),
      ),
    );
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/core/theme/app_text_styles.dart';
import 'package:memory_app/data/models/notebook_model.dart';
import 'package:memory_app/data/repositories/notebook_repository.dart';
import 'package:memory_app/presentation/widgets/star_background.dart';
import 'package:memory_app/presentation/widgets/notebook/markdown_preview.dart';

/// 笔记编辑页面
class NoteEditScreen extends StatefulWidget {
  final String? noteId;
  final String? notebookId;

  const NoteEditScreen({
    super.key,
    this.noteId,
    this.notebookId,
  });

  @override
  State<NoteEditScreen> createState() => _NoteEditScreenState();
}

class _NoteEditScreenState extends State<NoteEditScreen> {
  final NotebookRepository _repository = NotebookRepository();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final FocusNode _contentFocusNode = FocusNode();

  Note? _note;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _hasUnsavedChanges = false;
  bool _isPreviewMode = false;
  bool _isSplitView = false;

  // 自动保存定时器
  Timer? _autoSaveTimer;
  DateTime? _lastSaveTime;

  @override
  void initState() {
    super.initState();
    _loadData();

    // 监听内容变化
    _titleController.addListener(_onContentChanged);
    _contentController.addListener(_onContentChanged);
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _titleController.dispose();
    _contentController.dispose();
    _contentFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    if (widget.noteId != null && widget.noteId != 'new') {
      _note = await _repository.getNoteById(widget.noteId!);
      if (_note != null) {
        _titleController.text = _note!.title;
        _contentController.text = _note!.content ?? '';
      }
    }

    setState(() => _isLoading = false);
  }

  void _onContentChanged() {
    setState(() {
      _hasUnsavedChanges = true;
    });

    // 取消之前的定时器
    _autoSaveTimer?.cancel();

    // 设置新的自动保存定时器（3秒后）
    _autoSaveTimer = Timer(const Duration(seconds: 3), () {
      if (_hasUnsavedChanges && mounted) {
        _saveNote(autoSave: true);
      }
    });
  }

  Future<void> _saveNote({bool autoSave = false}) async {
    if (_titleController.text.trim().isEmpty) {
      if (!autoSave) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请输入笔记标题')),
        );
      }
      return;
    }

    if (!autoSave) {
      setState(() => _isSaving = true);
    }

    final now = DateTime.now();
    final noteId =
        widget.noteId ?? DateTime.now().millisecondsSinceEpoch.toString();

    // 提取标签
    final tags = _extractTags(_contentController.text);

    // 提取双向链接
    final linkedNoteIds = _extractLinks(_contentController.text);

    final note = Note(
      id: noteId,
      notebookId: widget.notebookId ?? _note?.notebookId ?? 'default',
      title: _titleController.text.trim(),
      content: _contentController.text,
      tags: tags,
      linkedNoteIds: linkedNoteIds,
      createdAt: _note?.createdAt ?? now,
      updatedAt: now,
    );

    if (_note == null) {
      await _repository.insertNote(note);
    } else {
      await _repository.updateNote(note);
    }

    _note = note;
    _lastSaveTime = now;

    setState(() {
      _hasUnsavedChanges = false;
      if (!autoSave) _isSaving = false;
    });

    if (!autoSave && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('笔记已保存'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  List<String> _extractTags(String content) {
    final tagPattern = RegExp(r'#(\w+)');
    return tagPattern
        .allMatches(content)
        .map((match) => match.group(1)!)
        .toSet()
        .toList();
  }

  List<String> _extractLinks(String content) {
    final linkPattern = RegExp(r'\[\[([^\]]+)\]\]');
    return linkPattern
        .allMatches(content)
        .map((match) => match.group(1)!)
        .toSet()
        .toList();
  }

  void _insertWikiLink() {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final before = text.substring(0, selection.start);
    final after = text.substring(selection.end);

    _contentController.text = '$before[[]]$after';
    _contentController.selection = TextSelection.collapsed(
      offset: selection.start + 2,
    );
    _contentFocusNode.requestFocus();
  }

  void _insertTag() {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final before = text.substring(0, selection.start);
    final after = text.substring(selection.end);

    _contentController.text = '${before}#';
    _contentController.selection = TextSelection.collapsed(
      offset: selection.start + 1,
    );
    _contentFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StarBackground(
        starCount: 30,
        child: SafeArea(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.deepOcean),
                )
              : _buildContent(),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        // 顶部工具栏
        _buildToolbar(),

        // 标题输入
        _buildTitleInput(),

        // 编辑/预览区域
        Expanded(
          child: _isSplitView ? _buildSplitView() : _buildSingleView(),
        ),

        // 底部状态栏
        _buildStatusBar(),
      ],
    );
  }

  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.darkSurface.withValues(alpha: 0.8),
        border: const Border(
          bottom: BorderSide(
            color: AppColors.glassBorder,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // 返回按钮
          IconButton(
            onPressed: () {
              if (_hasUnsavedChanges) {
                _showUnsavedDialog();
              } else {
                context.pop();
              }
            },
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),

          const SizedBox(width: 8),

          // 分隔线
          Container(
            width: 1,
            height: 24,
            color: AppColors.glassBorder,
          ),

          const SizedBox(width: 8),

          // 格式工具
          _buildToolbarButton(
            icon: Icons.format_bold,
            onTap: () => _insertFormatting('**', '**'),
          ),
          _buildToolbarButton(
            icon: Icons.format_italic,
            onTap: () => _insertFormatting('*', '*'),
          ),
          _buildToolbarButton(
            icon: Icons.format_list_bulleted,
            onTap: () => _insertFormatting('- ', ''),
          ),
          _buildToolbarButton(
            icon: Icons.format_quote,
            onTap: () => _insertFormatting('> ', ''),
          ),
          _buildToolbarButton(
            icon: Icons.code,
            onTap: () => _insertFormatting('```\n', '\n```'),
          ),

          // 双向链接和标签
          _buildToolbarButton(
            icon: Icons.link,
            onTap: _insertWikiLink,
            tooltip: '双向链接',
          ),
          _buildToolbarButton(
            icon: Icons.tag,
            onTap: _insertTag,
            tooltip: '标签',
          ),

          const Spacer(),

          // 视图切换
          _buildToolbarButton(
            icon: _isSplitView ? Icons.view_agenda : Icons.splitscreen,
            onTap: () {
              setState(() {
                _isSplitView = !_isSplitView;
                if (_isSplitView) _isPreviewMode = false;
              });
            },
            tooltip: _isSplitView ? '单视图' : '分屏',
          ),

          _buildToolbarButton(
            icon: _isPreviewMode ? Icons.edit : Icons.preview,
            onTap: () {
              setState(() {
                _isPreviewMode = !_isPreviewMode;
                if (_isPreviewMode) _isSplitView = false;
              });
            },
            tooltip: _isPreviewMode ? '编辑' : '预览',
          ),

          const SizedBox(width: 8),

          // 保存按钮
          if (_isSaving)
            const SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.deepOcean,
                  ),
                ),
              ),
            )
          else
            ElevatedButton.icon(
              onPressed: () => _saveNote(),
              icon: const Icon(Icons.save, size: 18),
              label: const Text('保存'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _hasUnsavedChanges
                    ? AppColors.deepOcean
                    : AppColors.deepOcean.withValues(alpha: 0.5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildToolbarButton({
    required IconData icon,
    required VoidCallback onTap,
    String? tooltip,
  }) {
    return Tooltip(
      message: tooltip ?? '',
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white70, size: 20),
        padding: const EdgeInsets.all(8),
      ),
    );
  }

  void _insertFormatting(String prefix, String suffix) {
    final text = _contentController.text;
    final selection = _contentController.selection;
    final selectedText = selection.textInside(text);

    final newText = text.substring(0, selection.start) +
        prefix +
        selectedText +
        suffix +
        text.substring(selection.end);

    _contentController.text = newText;
    _contentController.selection = TextSelection.collapsed(
      offset: selection.start + prefix.length + selectedText.length,
    );
    _contentFocusNode.requestFocus();
  }

  Widget _buildTitleInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: TextField(
        controller: _titleController,
        style: AppTextStyles.headlineMedium.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        decoration: InputDecoration(
          hintText: '笔记标题',
          hintStyle: AppTextStyles.headlineMedium.copyWith(
            color: AppColors.textDisabled,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildSingleView() {
    if (_isPreviewMode) {
      return _buildPreview();
    }
    return _buildEditor();
  }

  Widget _buildSplitView() {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: const BoxDecoration(
              border: Border(
                right: BorderSide(
                  color: AppColors.glassBorder,
                  width: 1,
                ),
              ),
            ),
            child: _buildEditor(),
          ),
        ),
        Expanded(
          child: _buildPreview(),
        ),
      ],
    );
  }

  Widget _buildEditor() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _contentController,
        focusNode: _contentFocusNode,
        style: AppTextStyles.bodyLarge.copyWith(
          color: AppColors.textPrimary,
          height: 1.8,
        ),
        decoration: InputDecoration(
          hintText:
              '开始写作...\n\n支持 Markdown 语法\n- 使用 [[笔记名称]] 创建双向链接\n- 使用 #标签名 添加标签',
          hintStyle: AppTextStyles.bodyLarge.copyWith(
            color: AppColors.textDisabled,
            height: 1.8,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
        maxLines: null,
        expands: true,
        keyboardType: TextInputType.multiline,
      ),
    );
  }

  Widget _buildPreview() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: MarkdownPreview(
          content: _contentController.text,
          notebookId: widget.notebookId ?? _note?.notebookId ?? '',
          onTagTap: (tag) {
            // 可以在这里实现标签筛选
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('标签: #$tag')),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatusBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.darkSurface.withValues(alpha: 0.8),
        border: const Border(
          top: BorderSide(
            color: AppColors.glassBorder,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // 字数统计
          Text(
            '${_contentController.text.length} 字',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textTertiary,
            ),
          ),

          const SizedBox(width: 16),

          // 标签数量
          if (_extractTags(_contentController.text).isNotEmpty)
            Text(
              '${_extractTags(_contentController.text).length} 个标签',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textTertiary,
              ),
            ),

          const Spacer(),

          // 保存状态
          if (_lastSaveTime != null)
            Text(
              '上次保存: ${_formatTime(_lastSaveTime!)}',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textTertiary,
              ),
            ),

          if (_hasUnsavedChanges)
            Container(
              margin: const EdgeInsets.only(left: 8),
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.amberWarmth,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inSeconds < 60) {
      return '刚刚';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes} 分钟前';
    } else {
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
  }

  void _showUnsavedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.darkSurface,
        title: Text(
          '未保存的更改',
          style: AppTextStyles.headlineSmall.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          '您有未保存的更改，是否保存？',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.pop();
            },
            child: Text(
              '不保存',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _saveNote();
              if (mounted) context.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepOcean,
              foregroundColor: Colors.white,
            ),
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }
}

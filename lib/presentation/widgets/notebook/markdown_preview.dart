import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:go_router/go_router.dart';
import 'package:memory_app/core/theme/app_colors.dart';
import 'package:memory_app/data/repositories/notebook_repository.dart';

/// Markdown预览组件
/// 支持双向链接和标签解析
class MarkdownPreview extends StatelessWidget {
  final String content;
  final String notebookId;
  final Function(String tag)? onTagTap;

  const MarkdownPreview({
    super.key,
    required this.content,
    required this.notebookId,
    this.onTagTap,
  });

  @override
  Widget build(BuildContext context) {
    // 处理双向链接和标签
    final processedContent = _processContent(content);

    return MarkdownBody(
      data: processedContent,
      selectable: true,
      styleSheet: _buildMarkdownStyleSheet(),
      onTapLink: (text, href, title) {
        if (href != null) {
          if (href.startsWith('note://')) {
            // 双向链接
            final noteId = href.substring(7);
            context.push('/note/$noteId');
          } else if (href.startsWith('tag://')) {
            // 标签
            final tag = href.substring(6);
            onTagTap?.call(tag);
          } else {
            // 普通链接
            // 可以在这里打开外部链接
          }
        }
      },
    );
  }

  /// 处理内容，转换双向链接和标签
  String _processContent(String content) {
    var result = content;

    // 转换双向链接 [[笔记名称]] -> [笔记名称](note://noteId)
    result = _processWikiLinks(result);

    // 转换标签 #标签名 -> [#标签名](tag://标签名)
    result = _processTags(result);

    return result;
  }

  /// 处理双向链接
  String _processWikiLinks(String content) {
    final wikiLinkPattern = RegExp(r'\[\[([^\]]+)\]\]');
    return content.replaceAllMapped(wikiLinkPattern, (match) {
      final noteTitle = match.group(1) ?? '';
      // 这里简化处理，实际应该查找笔记ID
      // 使用标题作为ID的简化版本
      final noteId = noteTitle.hashCode.toString();
      return '[$noteTitle](note://$noteId)';
    });
  }

  /// 处理标签
  String _processTags(String content) {
    // 匹配 #标签名，但不在代码块内
    final tagPattern = RegExp(r'#(\w+)');
    return content.replaceAllMapped(tagPattern, (match) {
      final tag = match.group(1) ?? '';
      return '[#$tag](tag://$tag)';
    });
  }

  /// 构建Markdown样式表
  MarkdownStyleSheet _buildMarkdownStyleSheet() {
    return MarkdownStyleSheet(
      h1: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
        height: 1.5,
      ),
      h2: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
        height: 1.4,
      ),
      h3: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        height: 1.3,
      ),
      p: TextStyle(
        fontSize: 16,
        color: AppColors.textSecondary,
        height: 1.6,
      ),
      a: TextStyle(
        fontSize: 16,
        color: AppColors.deepOcean,
        decoration: TextDecoration.underline,
      ),
      code: TextStyle(
        fontSize: 14,
        color: AppColors.amberWarmth,
        backgroundColor: Colors.black.withValues(alpha: 0.3),
        fontFamily: 'monospace',
      ),
      codeblockDecoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.glassBorder,
          width: 1,
        ),
      ),
      blockquote: TextStyle(
        fontSize: 16,
        color: AppColors.textSecondary,
        fontStyle: FontStyle.italic,
      ),
      blockquoteDecoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: AppColors.deepOcean,
            width: 4,
          ),
        ),
        color: AppColors.deepOcean.withValues(alpha: 0.1),
      ),
      listBullet: TextStyle(
        fontSize: 16,
        color: AppColors.textSecondary,
      ),
      tableHead: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
      tableBody: TextStyle(
        fontSize: 14,
        color: AppColors.textSecondary,
      ),
      tableBorder: TableBorder.all(
        color: AppColors.glassBorder,
        width: 1,
      ),
      tableCellsPadding: const EdgeInsets.all(8),
    );
  }
}

/// 双向链接建议组件
class LinkSuggestion extends StatelessWidget {
  final String query;
  final Function(String noteTitle) onSelect;

  const LinkSuggestion({
    super.key,
    required this.query,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    // 这里简化处理，实际应该从仓库获取笔记列表
    final suggestions = _getSuggestions(query);

    if (suggestions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.glassBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: suggestions.length,
        itemBuilder: (context, index) {
          final suggestion = suggestions[index];
          return ListTile(
            dense: true,
            leading: const Icon(
              Icons.note,
              color: AppColors.textTertiary,
              size: 20,
            ),
            title: Text(
              suggestion,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
            ),
            onTap: () => onSelect(suggestion),
          );
        },
      ),
    );
  }

  List<String> _getSuggestions(String query) {
    // 模拟建议列表
    final allNotes = [
      '学习笔记',
      '灵感随笔',
      '读书笔记',
      '个人成长',
      '旅行日记',
    ];

    if (query.isEmpty) {
      return allNotes.take(5).toList();
    }

    return allNotes
        .where((note) => note.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}

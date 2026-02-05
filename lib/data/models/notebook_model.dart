import 'package:freezed_annotation/freezed_annotation.dart';

part 'notebook_model.freezed.dart';
part 'notebook_model.g.dart';

/// 笔记本模型
/// 用于悟道随笔模块
@freezed
class Notebook with _$Notebook {
  const factory Notebook({
    required String id,
    required String title,
    String? description,
    String? coverImagePath,
    @Default(0) int colorIndex,
    DateTime? createdAt,
    DateTime? updatedAt,
    @Default(0) int noteCount,
  }) = _Notebook;

  factory Notebook.fromJson(Map<String, dynamic> json) =>
      _$NotebookFromJson(json);

  /// 创建新的笔记本
  factory Notebook.create({
    required String title,
    String? description,
    String? coverImagePath,
    int colorIndex = 0,
  }) {
    return Notebook(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      coverImagePath: coverImagePath,
      colorIndex: colorIndex,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}

/// 笔记模型
@freezed
class Note with _$Note {
  const factory Note({
    required String id,
    required String notebookId,
    required String title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    @Default([]) List<String> tags,
    @Default([]) List<String> linkedNoteIds,
  }) = _Note;

  factory Note.fromJson(Map<String, dynamic> json) => _$NoteFromJson(json);

  /// 创建新笔记
  factory Note.create({
    required String notebookId,
    required String title,
    String? content,
    List<String>? tags,
  }) {
    return Note(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      notebookId: notebookId,
      title: title,
      content: content,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      tags: tags ?? [],
    );
  }
}

/// 笔记链接关系模型
/// 用于知识图谱
@freezed
class NoteLink with _$NoteLink {
  const factory NoteLink({
    required String id,
    required String sourceNoteId,
    required String targetNoteId,
    DateTime? createdAt,
  }) = _NoteLink;

  factory NoteLink.fromJson(Map<String, dynamic> json) =>
      _$NoteLinkFromJson(json);

  /// 创建链接
  factory NoteLink.create({
    required String sourceNoteId,
    required String targetNoteId,
  }) {
    return NoteLink(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sourceNoteId: sourceNoteId,
      targetNoteId: targetNoteId,
      createdAt: DateTime.now(),
    );
  }
}

/// 知识图谱节点
class GraphNode {
  final String id;
  final String title;
  final double x;
  final double y;
  final int colorIndex;
  final String? notebookId;

  GraphNode({
    required this.id,
    required this.title,
    this.x = 0,
    this.y = 0,
    this.colorIndex = 0,
    this.notebookId,
  });

  GraphNode copyWith({
    String? id,
    String? title,
    double? x,
    double? y,
    int? colorIndex,
    String? notebookId,
  }) {
    return GraphNode(
      id: id ?? this.id,
      title: title ?? this.title,
      x: x ?? this.x,
      y: y ?? this.y,
      colorIndex: colorIndex ?? this.colorIndex,
      notebookId: notebookId ?? this.notebookId,
    );
  }
}

/// 知识图谱边
class GraphEdge {
  final String id;
  final String sourceId;
  final String targetId;

  GraphEdge({
    required this.id,
    required this.sourceId,
    required this.targetId,
  });
}

/// 知识图谱数据
class GraphData {
  final List<GraphNode> nodes;
  final List<GraphEdge> edges;

  GraphData({
    required this.nodes,
    required this.edges,
  });
}

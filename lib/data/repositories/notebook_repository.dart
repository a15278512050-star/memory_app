import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:memory_app/data/database/database_helper.dart';
import 'package:memory_app/data/models/notebook_model.dart';

/// 笔记本数据仓库
class NotebookRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  
  // SharedPreferences 键名
  static const String _notebooksKey = 'notebooks';
  static const String _notesKey = 'notes';
  static const String _linksKey = 'links';

  /// 获取 SharedPreferences 实例
  Future<SharedPreferences> get _prefs async => await SharedPreferences.getInstance();

  /// 获取所有笔记本
  Future<List<Notebook>> getAllNotebooks() async {
    if (kIsWeb) {
      final prefs = await _prefs;
      final notebooksJson = prefs.getStringList(_notebooksKey);
      final isInitialized = prefs.getBool('notebooks_initialized') ?? false;
      if (!isInitialized && (notebooksJson == null || notebooksJson.isEmpty)) {
        // 初始化示例数据
        await _initWebData();
        await prefs.setBool('notebooks_initialized', true);
        return _getNotebooksFromPrefs();
      }
      return _getNotebooksFromPrefs();
    }

    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableNotebooks,
      orderBy: 'updated_at DESC',
    );
    return maps.map((map) => _mapToNotebook(map)).toList();
  }

  /// 从 SharedPreferences 获取笔记本
  Future<List<Notebook>> _getNotebooksFromPrefs() async {
    final prefs = await _prefs;
    final notebooksJson = prefs.getStringList(_notebooksKey) ?? [];
    return notebooksJson
        .map((json) => Notebook.fromJson(jsonDecode(json)))
        .toList();
  }

  /// 保存笔记本到 SharedPreferences
  Future<void> _saveNotebooksToPrefs(List<Notebook> notebooks) async {
    final prefs = await _prefs;
    final notebooksJson = notebooks
        .map((notebook) => jsonEncode(notebook.toJson()))
        .toList();
    await prefs.setStringList(_notebooksKey, notebooksJson);
  }

  /// 根据ID获取笔记本
  Future<Notebook?> getNotebookById(String id) async {
    if (kIsWeb) {
      // 先检查是否需要初始化数据
      final prefs = await _prefs;
      final notebooksJson = prefs.getStringList(_notebooksKey);
      if (notebooksJson == null || notebooksJson.isEmpty) {
        await _initWebData();
      }
      
      final notebooks = await _getNotebooksFromPrefs();
      try {
        return notebooks.firstWhere((n) => n.id == id);
      } catch (_) {
        return null;
      }
    }

    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableNotebooks,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return _mapToNotebook(maps.first);
  }

  /// 插入笔记本
  Future<String> insertNotebook(Notebook notebook) async {
    if (kIsWeb) {
      final notebooks = await _getNotebooksFromPrefs();
      notebooks.add(notebook);
      await _saveNotebooksToPrefs(notebooks);
      return notebook.id;
    }

    final db = await _dbHelper.database;
    await db.insert(
      DatabaseHelper.tableNotebooks,
      _notebookToMap(notebook),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return notebook.id;
  }

  /// 更新笔记本
  Future<int> updateNotebook(Notebook notebook) async {
    if (kIsWeb) {
      final notebooks = await _getNotebooksFromPrefs();
      final index = notebooks.indexWhere((n) => n.id == notebook.id);
      if (index >= 0) {
        notebooks[index] = notebook;
        await _saveNotebooksToPrefs(notebooks);
        return 1;
      }
      return 0;
    }

    final db = await _dbHelper.database;
    return await db.update(
      DatabaseHelper.tableNotebooks,
      _notebookToMap(notebook),
      where: 'id = ?',
      whereArgs: [notebook.id],
    );
  }

  /// 删除笔记本
  Future<int> deleteNotebook(String id) async {
    if (kIsWeb) {
      final notebooks = await _getNotebooksFromPrefs();
      // 创建新列表，排除要删除的笔记本
      final updatedNotebooks = notebooks.where((n) => n.id != id).toList();
      await _saveNotebooksToPrefs(updatedNotebooks);

      // 同时删除相关笔记
      final notes = await _getNotesFromPrefs();
      final updatedNotes = notes.where((n) => n.notebookId != id).toList();
      await _saveNotesToPrefs(updatedNotes);

      return 1;
    }

    final db = await _dbHelper.database;
    // 先删除相关笔记
    await db.delete(
      DatabaseHelper.tableNotes,
      where: 'notebook_id = ?',
      whereArgs: [id],
    );
    return await db.delete(
      DatabaseHelper.tableNotebooks,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== 笔记相关 ====================

  /// 获取笔记本下的所有笔记
  Future<List<Note>> getNotesByNotebook(String notebookId) async {
    if (kIsWeb) {
      // 先检查是否需要初始化数据
      final prefs = await _prefs;
      final notebooksJson = prefs.getStringList(_notebooksKey);
      if (notebooksJson == null || notebooksJson.isEmpty) {
        await _initWebData();
      }
      
      final notes = await _getNotesFromPrefs();
      return notes
          .where((note) => note.notebookId == notebookId)
          .toList()
        ..sort((a, b) => (b.updatedAt ?? DateTime(0)).compareTo(a.updatedAt ?? DateTime(0)));
    }

    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableNotes,
      where: 'notebook_id = ?',
      whereArgs: [notebookId],
      orderBy: 'updated_at DESC',
    );
    return maps.map((map) => _mapToNote(map)).toList();
  }

  /// 从 SharedPreferences 获取笔记
  Future<List<Note>> _getNotesFromPrefs() async {
    final prefs = await _prefs;
    final notesJson = prefs.getStringList(_notesKey) ?? [];
    return notesJson
        .map((json) => Note.fromJson(jsonDecode(json)))
        .toList();
  }

  /// 保存笔记到 SharedPreferences
  Future<void> _saveNotesToPrefs(List<Note> notes) async {
    final prefs = await _prefs;
    final notesJson = notes
        .map((note) => jsonEncode(note.toJson()))
        .toList();
    await prefs.setStringList(_notesKey, notesJson);
  }

  /// 根据ID获取笔记
  Future<Note?> getNoteById(String id) async {
    if (kIsWeb) {
      final notes = await _getNotesFromPrefs();
      try {
        return notes.firstWhere((n) => n.id == id);
      } catch (_) {
        return null;
      }
    }

    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableNotes,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return _mapToNote(maps.first);
  }

  /// 插入笔记
  Future<String> insertNote(Note note) async {
    if (kIsWeb) {
      final notes = await _getNotesFromPrefs();
      notes.add(note);
      await _saveNotesToPrefs(notes);
      await _updateNotebookNoteCount(note.notebookId);
      return note.id;
    }

    final db = await _dbHelper.database;
    await db.insert(
      DatabaseHelper.tableNotes,
      _noteToMap(note),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _updateNoteCount(db, note.notebookId);
    return note.id;
  }

  /// 更新笔记
  Future<int> updateNote(Note note) async {
    if (kIsWeb) {
      final notes = await _getNotesFromPrefs();
      final index = notes.indexWhere((n) => n.id == note.id);
      if (index >= 0) {
        notes[index] = note;
        await _saveNotesToPrefs(notes);
        await _updateNotebookNoteCount(note.notebookId);
        return 1;
      }
      return 0;
    }

    final db = await _dbHelper.database;
    return await db.update(
      DatabaseHelper.tableNotes,
      _noteToMap(note),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  /// 删除笔记
  Future<int> deleteNote(String id) async {
    if (kIsWeb) {
      final notes = await _getNotesFromPrefs();
      final note = notes.firstWhere((n) => n.id == id);
      notes.removeWhere((n) => n.id == id);
      await _saveNotesToPrefs(notes);
      
      // 删除相关链接
      final links = await _getLinksFromPrefs();
      links.removeWhere(
          (link) => link.sourceNoteId == id || link.targetNoteId == id);
      await _saveLinksToPrefs(links);
      
      await _updateNotebookNoteCount(note.notebookId);
      return 1;
    }

    final db = await _dbHelper.database;
    final note = await db.query(
      DatabaseHelper.tableNotes,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (note.isNotEmpty) {
      final notebookId = note.first['notebook_id'] as String;
      final result = await db.delete(
        DatabaseHelper.tableNotes,
        where: 'id = ?',
        whereArgs: [id],
      );
      await _updateNoteCount(db, notebookId);
      return result;
    }
    return 0;
  }

  /// 创建笔记链接
  Future<String> createNoteLink(String sourceNoteId, String targetNoteId) async {
    if (kIsWeb) {
      final link = NoteLink.create(
        sourceNoteId: sourceNoteId,
        targetNoteId: targetNoteId,
      );
      final links = await _getLinksFromPrefs();
      links.add(link);
      await _saveLinksToPrefs(links);
      return link.id;
    }

    final db = await _dbHelper.database;
    final link = NoteLink.create(
      sourceNoteId: sourceNoteId,
      targetNoteId: targetNoteId,
    );
    await db.insert(
      DatabaseHelper.tableNoteLinks,
      _noteLinkToMap(link),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return link.id;
  }

  /// 获取笔记的链接
  Future<List<NoteLink>> getNoteLinks(String noteId) async {
    if (kIsWeb) {
      final links = await _getLinksFromPrefs();
      return links
          .where((link) =>
              link.sourceNoteId == noteId || link.targetNoteId == noteId)
          .toList();
    }

    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableNoteLinks,
      where: 'source_note_id = ? OR target_note_id = ?',
      whereArgs: [noteId, noteId],
    );
    return maps.map((map) => _mapToNoteLink(map)).toList();
  }

  /// 从 SharedPreferences 获取链接
  Future<List<NoteLink>> _getLinksFromPrefs() async {
    final prefs = await _prefs;
    final linksJson = prefs.getStringList(_linksKey) ?? [];
    return linksJson
        .map((json) => NoteLink.fromJson(jsonDecode(json)))
        .toList();
  }

  /// 保存链接到 SharedPreferences
  Future<void> _saveLinksToPrefs(List<NoteLink> links) async {
    final prefs = await _prefs;
    final linksJson = links
        .map((link) => jsonEncode(link.toJson()))
        .toList();
    await prefs.setStringList(_linksKey, linksJson);
  }

  // ==================== 知识图谱 ====================

  /// 获取知识图谱数据
  Future<GraphData> getGraphData({String? notebookId}) async {
    if (kIsWeb) {
      var notes = await _getNotesFromPrefs();
      if (notebookId != null) {
        notes = notes.where((n) => n.notebookId == notebookId).toList();
      }

      final notebooks = await _getNotebooksFromPrefs();
      final nodes = notes.map((note) {
        final notebook = notebooks.firstWhere(
          (n) => n.id == note.notebookId,
          orElse: () => Notebook.create(title: '默认', colorIndex: 0),
        );
        return GraphNode(
          id: note.id,
          title: note.title,
          notebookId: note.notebookId,
          colorIndex: notebook.colorIndex,
        );
      }).toList();

      final noteIds = nodes.map((n) => n.id).toSet();
      final links = await _getLinksFromPrefs();
      final edges = links
          .where((link) =>
              noteIds.contains(link.sourceNoteId) &&
              noteIds.contains(link.targetNoteId))
          .map((link) => GraphEdge(
                id: link.id,
                sourceId: link.sourceNoteId,
                targetId: link.targetNoteId,
              ))
          .toList();

      return GraphData(nodes: nodes, edges: edges);
    }

    final db = await _dbHelper.database;
    String whereClause = '';
    List<dynamic> whereArgs = [];
    if (notebookId != null) {
      whereClause = 'WHERE notebook_id = ?';
      whereArgs = [notebookId];
    }

    final noteMaps = await db.rawQuery('''
      SELECT n.*, nb.color_index as notebook_color
      FROM ${DatabaseHelper.tableNotes} n
      JOIN ${DatabaseHelper.tableNotebooks} nb ON n.notebook_id = nb.id
      $whereClause
    ''', whereArgs);

    final nodes = noteMaps.map((map) {
      return GraphNode(
        id: map['id'] as String,
        title: map['title'] as String,
        notebookId: map['notebook_id'] as String,
        colorIndex: map['notebook_color'] as int,
      );
    }).toList();

    final noteIds = nodes.map((n) => n.id).toSet();
    final linkMaps = await db.query(DatabaseHelper.tableNoteLinks);
    final edges = linkMaps
        .where((link) =>
            noteIds.contains(link['source_note_id']) &&
            noteIds.contains(link['target_note_id']))
        .map((link) => GraphEdge(
              id: link['id'] as String,
              sourceId: link['source_note_id'] as String,
              targetId: link['target_note_id'] as String,
            ))
        .toList();

    return GraphData(nodes: nodes, edges: edges);
  }

  /// 更新笔记本笔记数量
  Future<void> _updateNotebookNoteCount(String notebookId) async {
    final notes = await _getNotesFromPrefs();
    final count = notes.where((note) => note.notebookId == notebookId).length;
    
    final notebooks = await _getNotebooksFromPrefs();
    final index = notebooks.indexWhere((n) => n.id == notebookId);
    if (index >= 0) {
      notebooks[index] = notebooks[index].copyWith(noteCount: count);
      await _saveNotebooksToPrefs(notebooks);
    }
  }

  /// 初始化 Web 数据
  Future<void> _initWebData() async {
    // 创建示例笔记本
    final notebooks = [
      Notebook.create(title: '学习笔记', description: '技术学习记录', colorIndex: 0),
      Notebook.create(title: '灵感随笔', description: '随想随记', colorIndex: 2),
      Notebook.create(title: '读书笔记', description: '阅读心得', colorIndex: 1),
      Notebook.create(title: '个人成长', description: '自我提升记录', colorIndex: 3),
      Notebook.create(title: '旅行日记', description: '旅途中的见闻', colorIndex: 4),
      Notebook.create(title: '美食笔记', description: '美食探索记录', colorIndex: 0),
      Notebook.create(title: '摄影集', description: '光影瞬间', colorIndex: 2),
      Notebook.create(title: '音乐收藏', description: '喜欢的旋律', colorIndex: 1),
      Notebook.create(title: '电影笔记', description: '观影记录', colorIndex: 3),
      Notebook.create(title: '健康管理', description: '健康生活', colorIndex: 4),
      Notebook.create(title: '财务规划', description: '理财记录', colorIndex: 0),
      Notebook.create(title: '工作计划', description: '职业发展', colorIndex: 2),
      Notebook.create(title: '创意灵感', description: '创意收集', colorIndex: 1),
      Notebook.create(title: '人际关系', description: '社交记录', colorIndex: 3),
      Notebook.create(title: '冥想日志', description: '内心平静', colorIndex: 4),
    ];

    await _saveNotebooksToPrefs(notebooks);
    
    // 创建示例笔记
    final notes = [
      Note(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        notebookId: notebooks[0].id,
        title: 'Flutter 学习笔记',
        content: '''
# Flutter 学习笔记

## 基础组件

- **StatelessWidget**: 无状态组件
- **StatefulWidget**: 有状态组件

## 状态管理

使用 [[状态管理]] 来管理应用状态。

## 标签

#flutter #dart #mobile
        ''',
        tags: ['flutter', 'dart', 'mobile'],
        linkedNoteIds: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Note(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        notebookId: notebooks[1].id,
        title: '今日灵感',
        content: '''
# 今日灵感

> 创意来源于生活

今天的想法：
- 做一个记忆管理应用
- 记录生活中的美好瞬间
- 使用 #记忆 #生活 标签
        ''',
        tags: ['记忆', '生活'],
        linkedNoteIds: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    await _saveNotesToPrefs(notes);
    
    // 更新笔记本计数
    for (final notebook in notebooks) {
      await _updateNotebookNoteCount(notebook.id);
    }
  }

  // ==================== 数据转换 ====================

  Notebook _mapToNotebook(Map<String, dynamic> map) {
    return Notebook(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String?,
      coverImagePath: map['cover_image_path'] as String?,
      colorIndex: map['color_index'] as int? ?? 0,
      createdAt: map['created_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int)
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int)
          : null,
      noteCount: map['note_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> _notebookToMap(Notebook notebook) {
    return {
      'id': notebook.id,
      'title': notebook.title,
      'description': notebook.description,
      'cover_image_path': notebook.coverImagePath,
      'color_index': notebook.colorIndex,
      'created_at': notebook.createdAt?.millisecondsSinceEpoch,
      'updated_at': notebook.updatedAt?.millisecondsSinceEpoch,
      'note_count': notebook.noteCount,
    };
  }

  Note _mapToNote(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as String,
      notebookId: map['notebook_id'] as String,
      title: map['title'] as String,
      content: map['content'] as String?,
      tags: (map['tags'] as String?)?.split(',') ?? [],
      linkedNoteIds:
          (map['linked_note_ids'] as String?)?.split(',') ?? [],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    );
  }

  Map<String, dynamic> _noteToMap(Note note) {
    return {
      'id': note.id,
      'notebook_id': note.notebookId,
      'title': note.title,
      'content': note.content,
      'tags': note.tags.join(','),
      'linked_note_ids': note.linkedNoteIds.join(','),
      'created_at': note.createdAt?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
      'updated_at': note.updatedAt?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
    };
  }

  NoteLink _mapToNoteLink(Map<String, dynamic> map) {
    return NoteLink(
      id: map['id'] as String,
      sourceNoteId: map['source_note_id'] as String,
      targetNoteId: map['target_note_id'] as String,
      createdAt:
          DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }

  Map<String, dynamic> _noteLinkToMap(NoteLink link) {
    return {
      'id': link.id,
      'source_note_id': link.sourceNoteId,
      'target_note_id': link.targetNoteId,
      'created_at': link.createdAt?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
    };
  }

  Future<void> _updateNoteCount(Database db, String notebookId) async {
    final count = Sqflite.firstIntValue(await db.rawQuery('''
      SELECT COUNT(*) FROM ${DatabaseHelper.tableNotes}
      WHERE notebook_id = ?
    ''', [notebookId]));

    await db.update(
      DatabaseHelper.tableNotebooks,
      {'note_count': count},
      where: 'id = ?',
      whereArgs: [notebookId],
    );
  }
}

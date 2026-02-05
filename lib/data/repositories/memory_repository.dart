import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:memory_app/data/database/database_helper.dart';
import 'package:memory_app/data/models/memory_model.dart';

/// 回忆数据仓库
class MemoryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // SharedPreferences 键名
  static const String _memoriesKey = 'memories';

  /// 获取 SharedPreferences 实例
  Future<SharedPreferences> get _prefs async =>
      await SharedPreferences.getInstance();

  /// 获取所有回忆
  Future<List<Memory>> getAllMemories() async {
    if (kIsWeb) {
      final prefs = await _prefs;
      final memoriesJson = prefs.getStringList(_memoriesKey);
      final isInitialized = prefs.getBool('memories_initialized') ?? false;
      if (!isInitialized && (memoriesJson == null || memoriesJson.isEmpty)) {
        await _initWebData();
        await prefs.setBool('memories_initialized', true);
        return _getMemoriesFromPrefs();
      }
      return _getMemoriesFromPrefs();
    }

    // 移动/桌面平台使用SQLite
    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableMemories,
      orderBy: 'memory_date DESC',
    );
    return maps.map((map) => _mapToMemory(map)).toList();
  }

  /// 从 SharedPreferences 获取回忆
  Future<List<Memory>> _getMemoriesFromPrefs() async {
    final prefs = await _prefs;
    final memoriesJson = prefs.getStringList(_memoriesKey) ?? [];
    return memoriesJson
        .map((json) => Memory.fromJson(jsonDecode(json)))
        .toList();
  }

  /// 保存回忆到 SharedPreferences
  Future<void> _saveMemoriesToPrefs(List<Memory> memories) async {
    final prefs = await _prefs;
    final memoriesJson = memories.map((m) => jsonEncode(m.toJson())).toList();
    await prefs.setStringList(_memoriesKey, memoriesJson);
  }

  /// 根据ID获取回忆
  Future<Memory?> getMemoryById(String id) async {
    if (kIsWeb) {
      final memories = await _getMemoriesFromPrefs();
      try {
        return memories.firstWhere((m) => m.id == id);
      } catch (_) {
        return null;
      }
    }

    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableMemories,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return _mapToMemory(maps.first);
  }

  /// 插入回忆
  Future<String> insertMemory(Memory memory) async {
    if (kIsWeb) {
      final memories = await _getMemoriesFromPrefs();
      memories.add(memory);
      memories.sort((a, b) => b.memoryDate.compareTo(a.memoryDate));
      await _saveMemoriesToPrefs(memories);
      return memory.id;
    }

    final db = await _dbHelper.database;
    await db.insert(
      DatabaseHelper.tableMemories,
      _memoryToMap(memory),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return memory.id;
  }

  /// 更新回忆
  Future<int> updateMemory(Memory memory) async {
    if (kIsWeb) {
      final memories = await _getMemoriesFromPrefs();
      final index = memories.indexWhere((m) => m.id == memory.id);
      if (index >= 0) {
        memories[index] = memory;
        memories.sort((a, b) => b.memoryDate.compareTo(a.memoryDate));
        await _saveMemoriesToPrefs(memories);
        return 1;
      }
      return 0;
    }

    final db = await _dbHelper.database;
    return await db.update(
      DatabaseHelper.tableMemories,
      _memoryToMap(memory),
      where: 'id = ?',
      whereArgs: [memory.id],
    );
  }

  /// 删除回忆
  Future<int> deleteMemory(String id) async {
    if (kIsWeb) {
      final memories = await _getMemoriesFromPrefs();
      // 创建新列表，排除要删除的回忆
      final updatedMemories = memories.where((m) => m.id != id).toList();
      await _saveMemoriesToPrefs(updatedMemories);
      return 1;
    }

    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseHelper.tableMemories,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// 获取收藏的回忆
  Future<List<Memory>> getFavoriteMemories() async {
    if (kIsWeb) {
      final memories = await _getMemoriesFromPrefs();
      return memories.where((m) => m.isFavorite).toList();
    }

    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableMemories,
      where: 'is_favorite = ?',
      whereArgs: [1],
      orderBy: 'memory_date DESC',
    );
    return maps.map((map) => _mapToMemory(map)).toList();
  }

  /// 按日期范围查询
  Future<List<Memory>> getMemoriesByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    if (kIsWeb) {
      final memories = await _getMemoriesFromPrefs();
      return memories.where((m) {
        return m.memoryDate.isAfter(startDate) &&
               m.memoryDate.isBefore(endDate);
      }).toList();
    }

    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableMemories,
      where: 'memory_date BETWEEN ? AND ?',
      whereArgs: [
        startDate.millisecondsSinceEpoch,
        endDate.millisecondsSinceEpoch,
      ],
      orderBy: 'memory_date DESC',
    );
    return maps.map((map) => _mapToMemory(map)).toList();
  }

  /// 按颜色索引筛选
  Future<List<Memory>> getMemoriesByColor(int colorIndex) async {
    if (kIsWeb) {
      final memories = await _getMemoriesFromPrefs();
      return memories.where((m) => m.colorIndex == colorIndex).toList();
    }

    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableMemories,
      where: 'color_index = ?',
      whereArgs: [colorIndex],
      orderBy: 'memory_date DESC',
    );
    return maps.map((map) => _mapToMemory(map)).toList();
  }

  /// 搜索回忆
  Future<List<Memory>> searchMemories(String keyword) async {
    if (kIsWeb) {
      final memories = await _getMemoriesFromPrefs();
      return memories.where((m) {
        return m.title.contains(keyword) ||
               (m.content?.contains(keyword) ?? false);
      }).toList();
    }

    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableMemories,
      where: 'title LIKE ? OR content LIKE ?',
      whereArgs: ['%$keyword%', '%$keyword%'],
      orderBy: 'memory_date DESC',
    );
    return maps.map((map) => _mapToMemory(map)).toList();
  }

  /// 获取回忆数量
  Future<int> getMemoryCount() async {
    if (kIsWeb) {
      final memories = await _getMemoriesFromPrefs();
      return memories.length;
    }

    final db = await _dbHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM ${DatabaseHelper.tableMemories}',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ==================== Web平台数据初始化 ====================

  Future<void> _initWebData() async {
    final sampleMemories = [
      Memory.create(
        title: '第一次看海',
        content: '站在海边，听着海浪的声音，感受着海风拂面，那一刻觉得世界如此广阔。',
        memoryDate: DateTime(2024, 6, 15),
        colorIndex: 1,
        feeling: '激动、自由',
        gain: '学会了放下烦恼',
      ),
      Memory.create(
        title: '毕业那天',
        content: '四年的大学生活画上句号，和朋友们在校园里拍照留念，约定十年后重聚。',
        memoryDate: DateTime(2024, 6, 20),
        colorIndex: 0,
        feeling: '不舍、期待',
        gain: '珍惜当下的每一刻',
      ),
      Memory.create(
        title: '学会做蛋糕',
        content: '第一次独立完成一个完整的蛋糕，虽然形状不太完美，但味道还不错。',
        memoryDate: DateTime(2024, 7, 8),
        colorIndex: 2,
        feeling: '成就感',
        gain: '坚持练习就能进步',
      ),
      Memory.create(
        title: '深夜的星空',
        content: '和好友一起露营，躺在草地上看星星，聊了很多关于未来的梦想。',
        memoryDate: DateTime(2024, 8, 12),
        colorIndex: 0,
        feeling: '宁静、温暖',
        gain: '友谊的可贵',
      ),
      Memory.create(
        title: '读完一本书',
        content: '终于读完了那本一直想读的书，做了很多笔记，收获满满。',
        memoryDate: DateTime(2024, 9, 1),
        colorIndex: 3,
        feeling: '充实',
        gain: '知识改变命运',
      ),
    ];

    await _saveMemoriesToPrefs(sampleMemories);
  }

  // ==================== 数据转换 ====================

  Memory _mapToMemory(Map<String, dynamic> map) {
    return Memory(
      id: map['id'] as String,
      title: map['title'] as String,
      content: map['content'] as String?,
      memoryDate: DateTime.fromMillisecondsSinceEpoch(
        map['memory_date'] as int,
      ),
      createdAt: map['created_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int)
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int)
          : null,
      colorIndex: map['color_index'] as int? ?? 0,
      feeling: map['feeling'] as String?,
      gain: map['gain'] as String?,
      message: map['message'] as String?,
      imagePaths: _parseImagePaths(map['image_paths'] as String?),
      videoPath: map['video_path'] as String?,
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> _memoryToMap(Memory memory) {
    return {
      'id': memory.id,
      'title': memory.title,
      'content': memory.content,
      'memory_date': memory.memoryDate.millisecondsSinceEpoch,
      'created_at': memory.createdAt?.millisecondsSinceEpoch,
      'updated_at': memory.updatedAt?.millisecondsSinceEpoch,
      'color_index': memory.colorIndex,
      'feeling': memory.feeling,
      'gain': memory.gain,
      'message': memory.message,
      'image_paths': memory.imagePaths.join(','),
      'video_path': memory.videoPath,
      'is_favorite': memory.isFavorite ? 1 : 0,
    };
  }

  List<String> _parseImagePaths(String? paths) {
    if (paths == null || paths.isEmpty) return [];
    return paths.split(',').where((p) => p.isNotEmpty).toList();
  }
}

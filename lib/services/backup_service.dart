import 'dart:convert';
import 'package:memory_app/data/models/memory_model.dart';
import 'package:memory_app/data/models/collection_model.dart';
import 'package:memory_app/data/models/notebook_model.dart';
import 'package:memory_app/data/repositories/memory_repository.dart';
import 'package:memory_app/data/repositories/collection_repository.dart';
import 'package:memory_app/data/repositories/notebook_repository.dart';

/// 数据备份服务
class BackupService {
  final MemoryRepository _memoryRepository = MemoryRepository();
  final CollectionRepository _collectionRepository = CollectionRepository();
  final NotebookRepository _notebookRepository = NotebookRepository();

  /// 导出所有数据为 JSON
  Future<Map<String, dynamic>> exportAllData() async {
    final memories = await _memoryRepository.getAllMemories();
    final collections = await _collectionRepository.getAllCollections();
    final items = await _collectionRepository.getAllItems();
    final notebooks = await _notebookRepository.getAllNotebooks();

    return {
      'version': '1.0.0',
      'exportTime': DateTime.now().toIso8601String(),
      'memories': memories.map((m) => m.toJson()).toList(),
      'collections': collections.map((c) => c.toJson()).toList(),
      'collectionItems': items.map((i) => i.toJson()).toList(),
      'notebooks': notebooks.map((n) => n.toJson()).toList(),
    };
  }

  /// 导出为 JSON 字符串
  Future<String> exportToJsonString() async {
    final data = await exportAllData();
    return jsonEncode(data);
  }

  /// 从 JSON 字符串导入数据
  Future<void> importFromJsonString(String jsonString) async {
    final data = jsonDecode(jsonString) as Map<String, dynamic>;
    await importFromMap(data);
  }

  /// 从 Map 导入数据
  Future<void> importFromMap(Map<String, dynamic> data) async {
    // 导入回忆
    if (data['memories'] != null) {
      final memories = (data['memories'] as List)
          .map((json) => Memory.fromJson(json))
          .toList();
      for (final memory in memories) {
        await _memoryRepository.insertMemory(memory);
      }
    }

    // 导入收藏分类
    if (data['collections'] != null) {
      final collections = (data['collections'] as List)
          .map((json) => Collection.fromJson(json))
          .toList();
      for (final collection in collections) {
        await _collectionRepository.insertCollection(collection);
      }
    }

    // 导入收藏项目
    if (data['collectionItems'] != null) {
      final items = (data['collectionItems'] as List)
          .map((json) => CollectionItem.fromJson(json))
          .toList();
      for (final item in items) {
        await _collectionRepository.insertItem(item);
      }
    }

    // 导入笔记本
    if (data['notebooks'] != null) {
      final notebooks = (data['notebooks'] as List)
          .map((json) => Notebook.fromJson(json))
          .toList();
      for (final notebook in notebooks) {
        await _notebookRepository.insertNotebook(notebook);
      }
    }
  }

  /// 获取备份文件大小
  Future<int> getBackupSize() async {
    final jsonString = await exportToJsonString();
    return jsonString.length;
  }

  /// 格式化备份大小
  String formatBackupSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
  }
}

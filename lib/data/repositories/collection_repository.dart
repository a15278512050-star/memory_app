import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:memory_app/data/database/database_helper.dart';
import 'package:memory_app/data/models/collection_model.dart';

/// 收藏数据仓库
class CollectionRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // SharedPreferences 键名
  static const String _collectionsKey = 'collections';
  static const String _itemsKey = 'collection_items';
  static const String _pagesKey = 'collection_pages';

  /// 获取 SharedPreferences 实例
  Future<SharedPreferences> get _prefs async =>
      await SharedPreferences.getInstance();

  /// 获取所有收藏分类
  Future<List<Collection>> getAllCollections() async {
    if (kIsWeb) {
      final prefs = await _prefs;
      final collectionsJson = prefs.getStringList(_collectionsKey);
      final isInitialized = prefs.getBool('collections_initialized') ?? false;
      if (!isInitialized &&
          (collectionsJson == null || collectionsJson.isEmpty)) {
        await _initWebData();
        await prefs.setBool('collections_initialized', true);
        return _getCollectionsFromPrefs();
      }
      return _getCollectionsFromPrefs();
    }

    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableCollections,
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => _mapToCollection(map)).toList();
  }

  /// 从 SharedPreferences 获取分类
  Future<List<Collection>> _getCollectionsFromPrefs() async {
    final prefs = await _prefs;
    final collectionsJson = prefs.getStringList(_collectionsKey) ?? [];
    return collectionsJson
        .map((json) => Collection.fromJson(jsonDecode(json)))
        .toList();
  }

  /// 保存分类到 SharedPreferences
  Future<void> _saveCollectionsToPrefs(List<Collection> collections) async {
    final prefs = await _prefs;
    final collectionsJson =
        collections.map((c) => jsonEncode(c.toJson())).toList();
    await prefs.setStringList(_collectionsKey, collectionsJson);
  }

  /// 根据ID获取分类
  Future<Collection?> getCollectionById(String id) async {
    if (kIsWeb) {
      final collections = await _getCollectionsFromPrefs();
      try {
        return collections.firstWhere((c) => c.id == id);
      } catch (_) {
        return null;
      }
    }

    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableCollections,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return _mapToCollection(maps.first);
  }

  /// 插入分类
  Future<String> insertCollection(Collection collection) async {
    if (kIsWeb) {
      final collections = await _getCollectionsFromPrefs();
      collections.add(collection);
      await _saveCollectionsToPrefs(collections);
      return collection.id;
    }

    final db = await _dbHelper.database;
    await db.insert(
      DatabaseHelper.tableCollections,
      _collectionToMap(collection),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return collection.id;
  }

  /// 更新分类
  Future<int> updateCollection(Collection collection) async {
    if (kIsWeb) {
      final collections = await _getCollectionsFromPrefs();
      final index = collections.indexWhere((c) => c.id == collection.id);
      if (index >= 0) {
        collections[index] = collection;
        await _saveCollectionsToPrefs(collections);
        return 1;
      }
      return 0;
    }

    final db = await _dbHelper.database;
    return await db.update(
      DatabaseHelper.tableCollections,
      _collectionToMap(collection),
      where: 'id = ?',
      whereArgs: [collection.id],
    );
  }

  /// 删除分类
  Future<int> deleteCollection(String id) async {
    if (kIsWeb) {
      // 获取相关项目和页面
      final items = await _getItemsFromPrefs();
      final itemsToDelete =
          items.where((item) => item.collectionId == id).toList();

      // 删除相关页面
      final pages = await _getPagesFromPrefs();
      final updatedPages = pages
          .where((p) => !itemsToDelete.any((item) => item.id == p.itemId))
          .toList();
      await _savePagesToPrefs(updatedPages);

      // 删除相关项目
      final updatedItems =
          items.where((item) => item.collectionId != id).toList();
      await _saveItemsToPrefs(updatedItems);

      // 删除分类
      final collections = await _getCollectionsFromPrefs();
      final updatedCollections = collections.where((c) => c.id != id).toList();
      await _saveCollectionsToPrefs(updatedCollections);

      return 1;
    }

    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseHelper.tableCollections,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== 收藏项目 ====================

  /// 获取所有收藏项目
  Future<List<CollectionItem>> getAllItems() async {
    if (kIsWeb) {
      return _getItemsFromPrefs();
    }

    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableCollectionItems,
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => _mapToCollectionItem(map)).toList();
  }

  /// 从 SharedPreferences 获取项目
  Future<List<CollectionItem>> _getItemsFromPrefs() async {
    final prefs = await _prefs;
    final itemsJson = prefs.getStringList(_itemsKey) ?? [];
    return itemsJson
        .map((json) => CollectionItem.fromJson(jsonDecode(json)))
        .toList();
  }

  /// 保存项目到 SharedPreferences
  Future<void> _saveItemsToPrefs(List<CollectionItem> items) async {
    final prefs = await _prefs;
    final itemsJson = items.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList(_itemsKey, itemsJson);
  }

  /// 获取分类下的所有项目
  Future<List<CollectionItem>> getItemsByCollection(String collectionId) async {
    if (kIsWeb) {
      final items = await _getItemsFromPrefs();
      return items.where((item) => item.collectionId == collectionId).toList();
    }

    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableCollectionItems,
      where: 'collection_id = ?',
      whereArgs: [collectionId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => _mapToCollectionItem(map)).toList();
  }

  /// 获取单个收藏项目
  Future<CollectionItem?> getItemById(String itemId) async {
    if (kIsWeb) {
      final items = await _getItemsFromPrefs();
      try {
        return items.firstWhere((item) => item.id == itemId);
      } catch (e) {
        return null;
      }
    }

    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableCollectionItems,
      where: 'id = ?',
      whereArgs: [itemId],
    );
    if (maps.isNotEmpty) {
      return _mapToCollectionItem(maps.first);
    }
    return null;
  }

  /// 插入收藏项目
  Future<String> insertItem(CollectionItem item) async {
    if (kIsWeb) {
      final items = await _getItemsFromPrefs();
      items.add(item);
      await _saveItemsToPrefs(items);
      await _updateCollectionItemCount(item.collectionId);
      return item.id;
    }

    final db = await _dbHelper.database;
    await db.insert(
      DatabaseHelper.tableCollectionItems,
      _collectionItemToMap(item),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _updateItemCount(db, item.collectionId);
    return item.id;
  }

  /// 删除收藏项目
  Future<int> deleteItem(String itemId) async {
    if (kIsWeb) {
      final items = await _getItemsFromPrefs();
      // 找到要删除的项目
      final itemToDelete = items.firstWhere(
        (i) => i.id == itemId,
        orElse: () => throw Exception('Item not found: $itemId'),
      );
      final collectionId = itemToDelete.collectionId;

      // 创建新列表，排除要删除的项目
      final updatedItems = items.where((i) => i.id != itemId).toList();
      await _saveItemsToPrefs(updatedItems);

      // 删除相关页面
      final pages = await _getPagesFromPrefs();
      final updatedPages = pages.where((p) => p.itemId != itemId).toList();
      await _savePagesToPrefs(updatedPages);

      await _updateCollectionItemCount(collectionId);
      return 1;
    }

    final db = await _dbHelper.database;
    final item = await db.query(
      DatabaseHelper.tableCollectionItems,
      where: 'id = ?',
      whereArgs: [itemId],
    );
    if (item.isNotEmpty) {
      final collectionId = item.first['collection_id'] as String;
      final result = await db.delete(
        DatabaseHelper.tableCollectionItems,
        where: 'id = ?',
        whereArgs: [itemId],
      );
      await _updateItemCount(db, collectionId);
      return result;
    }
    return 0;
  }

  // ==================== 页面管理 ====================

  /// 获取收藏项目的所有页面
  Future<List<CollectionItemPage>> getItemPages(String itemId) async {
    if (kIsWeb) {
      final pages = await _getPagesFromPrefs();
      return pages.where((p) => p.itemId == itemId).toList()
        ..sort((a, b) => a.pageIndex.compareTo(b.pageIndex));
    }

    final db = await _dbHelper.database;
    final maps = await db.query(
      DatabaseHelper.tableCollectionItemPages,
      where: 'item_id = ?',
      whereArgs: [itemId],
      orderBy: 'page_index ASC',
    );
    return maps.map((map) => _mapToCollectionItemPage(map)).toList();
  }

  /// 从 SharedPreferences 获取页面
  Future<List<CollectionItemPage>> _getPagesFromPrefs() async {
    final prefs = await _prefs;
    final pagesJson = prefs.getStringList(_pagesKey) ?? [];
    return pagesJson
        .map((json) => CollectionItemPage.fromJson(jsonDecode(json)))
        .toList();
  }

  /// 保存页面到 SharedPreferences
  Future<void> _savePagesToPrefs(List<CollectionItemPage> pages) async {
    final prefs = await _prefs;
    final pagesJson = pages.map((p) => jsonEncode(p.toJson())).toList();
    await prefs.setStringList(_pagesKey, pagesJson);
  }

  /// 添加页面
  Future<String> addPage(CollectionItemPage page) async {
    if (kIsWeb) {
      final pages = await _getPagesFromPrefs();
      pages.add(page);
      await _savePagesToPrefs(pages);
      return page.id;
    }

    final db = await _dbHelper.database;
    await db.insert(
      DatabaseHelper.tableCollectionItemPages,
      _collectionItemPageToMap(page),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return page.id;
  }

  /// 更新页面
  Future<int> updatePage(CollectionItemPage page) async {
    if (kIsWeb) {
      final pages = await _getPagesFromPrefs();
      final index = pages.indexWhere((p) => p.id == page.id);
      if (index >= 0) {
        pages[index] = page;
        await _savePagesToPrefs(pages);
        return 1;
      }
      return 0;
    }

    final db = await _dbHelper.database;
    return await db.update(
      DatabaseHelper.tableCollectionItemPages,
      _collectionItemPageToMap(page),
      where: 'id = ?',
      whereArgs: [page.id],
    );
  }

  /// 删除页面
  Future<int> deletePage(String pageId) async {
    if (kIsWeb) {
      final pages = await _getPagesFromPrefs();
      pages.removeWhere((p) => p.id == pageId);
      await _savePagesToPrefs(pages);
      return 1;
    }

    final db = await _dbHelper.database;
    return await db.delete(
      DatabaseHelper.tableCollectionItemPages,
      where: 'id = ?',
      whereArgs: [pageId],
    );
  }

  // ==================== Web平台数据初始化 ====================

  Future<void> _initWebData() async {
    // 创建示例分类
    final collections = [
      Collection.create(
        name: '旅行足迹',
        description: '记录去过的每一个地方',
        colorIndex: 1,
      ),
      Collection.create(
        name: '美食记忆',
        description: '舌尖上的美好回忆',
        colorIndex: 2,
      ),
      Collection.create(
        name: '摄影集',
        description: '用镜头捕捉的瞬间',
        colorIndex: 0,
      ),
      Collection.create(
        name: '艺术作品',
        description: '喜欢的画作和设计',
        colorIndex: 4,
      ),
    ];

    await _saveCollectionsToPrefs(collections);

    // 为每个分类添加示例项目
    final items = <CollectionItem>[];
    for (var i = 0; i < collections.length; i++) {
      final collection = collections[i];
      final itemCount = 3 + i * 2; // 3, 5, 7, 9

      for (var j = 0; j < itemCount; j++) {
        items.add(CollectionItem.create(
          collectionId: collection.id,
          title: '${collection.name} ${j + 1}',
          description: '这是${collection.name}的第${j + 1}个项目',
          imagePath: '',
        ));
      }

      // 更新分类的项目数量
      collections[i] = collection.copyWith(itemCount: itemCount);
    }

    await _saveItemsToPrefs(items);
    await _saveCollectionsToPrefs(collections);
  }

  Future<void> _updateCollectionItemCount(String collectionId) async {
    final items = await _getItemsFromPrefs();
    final count =
        items.where((item) => item.collectionId == collectionId).length;

    final collections = await _getCollectionsFromPrefs();
    final index = collections.indexWhere((c) => c.id == collectionId);
    if (index >= 0) {
      // 创建新列表，更新指定分类的 itemCount
      final updatedCollections = List<Collection>.from(collections);
      updatedCollections[index] = collections[index].copyWith(itemCount: count);
      await _saveCollectionsToPrefs(updatedCollections);
    }
  }

  // ==================== 数据转换 ====================

  Collection _mapToCollection(Map<String, dynamic> map) {
    return Collection(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      coverImagePath: map['cover_image_path'] as String?,
      colorIndex: map['color_index'] as int? ?? 0,
      createdAt: map['created_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int)
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int)
          : null,
      itemCount: map['item_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> _collectionToMap(Collection collection) {
    return {
      'id': collection.id,
      'name': collection.name,
      'description': collection.description,
      'cover_image_path': collection.coverImagePath,
      'color_index': collection.colorIndex,
      'created_at': collection.createdAt?.millisecondsSinceEpoch,
      'updated_at': collection.updatedAt?.millisecondsSinceEpoch,
      'item_count': collection.itemCount,
    };
  }

  CollectionItem _mapToCollectionItem(Map<String, dynamic> map) {
    return CollectionItem(
      id: map['id'] as String,
      collectionId: map['collection_id'] as String,
      title: map['title'] as String,
      description: map['description'] as String?,
      imagePath: map['image_path'] as String?,
      coverUrl: map['cover_url'] as String?,
      videoUrl: map['video_url'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int)
          : null,
      addedAt: map['added_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['added_at'] as int)
          : null,
      rating: map['rating'] as double?,
      pageCount: map['page_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> _collectionItemToMap(CollectionItem item) {
    return {
      'id': item.id,
      'collection_id': item.collectionId,
      'title': item.title,
      'description': item.description,
      'image_path': item.imagePath,
      'cover_url': item.coverUrl,
      'video_url': item.videoUrl,
      'created_at': item.createdAt?.millisecondsSinceEpoch,
      'added_at': item.addedAt?.millisecondsSinceEpoch,
      'rating': item.rating,
      'page_count': item.pageCount,
    };
  }

  CollectionItemPage _mapToCollectionItemPage(Map<String, dynamic> map) {
    return CollectionItemPage(
      id: map['id'] as String,
      itemId: map['item_id'] as String,
      pageIndex: map['page_index'] as int,
      backgroundColorIndex: map['background_color_index'] as int? ?? 0,
      content: map['content'] as String?,
      imagePath: map['image_path'] as String?,
      videoPath: map['video_path'] as String?,
      thought: map['thought'] as String?,
    );
  }

  Map<String, dynamic> _collectionItemPageToMap(CollectionItemPage page) {
    return {
      'id': page.id,
      'item_id': page.itemId,
      'page_index': page.pageIndex,
      'background_color_index': page.backgroundColorIndex,
      'content': page.content,
      'image_path': page.imagePath,
      'video_path': page.videoPath,
      'thought': page.thought,
    };
  }

  Future<void> _updateItemCount(Database db, String collectionId) async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM ${DatabaseHelper.tableCollectionItems} WHERE collection_id = ?',
      [collectionId],
    );
    final count = Sqflite.firstIntValue(result) ?? 0;
    await db.update(
      DatabaseHelper.tableCollections,
      {'item_count': count},
      where: 'id = ?',
      whereArgs: [collectionId],
    );
  }
}

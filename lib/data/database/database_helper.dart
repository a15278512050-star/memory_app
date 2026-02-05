import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

/// 数据库帮助类
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  /// 数据库名称
  static const String _databaseName = 'memory_app.db';

  /// 数据库版本
  static const int _databaseVersion = 1;

  /// 表名
  static const String tableMemories = 'memories';
  static const String tableCollections = 'collections';
  static const String tableCollectionItems = 'collection_items';
  static const String tableCollectionItemPages = 'collection_item_pages';
  static const String tableNotebooks = 'notebooks';
  static const String tableNotes = 'notes';
  static const String tableNoteLinks = 'note_links';

  /// 获取数据库实例
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// 初始化数据库
  Future<Database> _initDatabase() async {
    // Web平台使用内存数据库
    if (kIsWeb) {
      return await openDatabase(
        inMemoryDatabasePath,
        version: _databaseVersion,
        onCreate: _onCreate,
      );
    }

    // 移动/桌面平台使用文件数据库
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// 创建表
  Future<void> _onCreate(Database db, int version) async {
    // 回忆表
    await db.execute('''
      CREATE TABLE $tableMemories (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        content TEXT,
        memory_date INTEGER NOT NULL,
        created_at INTEGER,
        updated_at INTEGER,
        color_index INTEGER DEFAULT 0,
        feeling TEXT,
        gain TEXT,
        message TEXT,
        image_paths TEXT,
        video_path TEXT,
        is_favorite INTEGER DEFAULT 0
      )
    ''');

    // 收藏分类表
    await db.execute('''
      CREATE TABLE $tableCollections (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        cover_image_path TEXT,
        color_index INTEGER DEFAULT 0,
        created_at INTEGER,
        updated_at INTEGER,
        item_count INTEGER DEFAULT 0
      )
    ''');

    // 收藏项目表
    await db.execute('''
      CREATE TABLE $tableCollectionItems (
        id TEXT PRIMARY KEY,
        collection_id TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        image_path TEXT NOT NULL,
        created_at INTEGER,
        page_count INTEGER DEFAULT 0,
        FOREIGN KEY (collection_id) REFERENCES $tableCollections (id) ON DELETE CASCADE
      )
    ''');

    // 收藏项目页面表
    await db.execute('''
      CREATE TABLE $tableCollectionItemPages (
        id TEXT PRIMARY KEY,
        item_id TEXT NOT NULL,
        page_index INTEGER NOT NULL,
        background_color_index INTEGER DEFAULT 0,
        content TEXT,
        image_path TEXT,
        video_path TEXT,
        thought TEXT,
        created_at INTEGER,
        FOREIGN KEY (item_id) REFERENCES $tableCollectionItems (id) ON DELETE CASCADE
      )
    ''');

    // 笔记本表
    await db.execute('''
      CREATE TABLE $tableNotebooks (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        cover_image_path TEXT,
        color_index INTEGER DEFAULT 0,
        created_at INTEGER,
        updated_at INTEGER,
        note_count INTEGER DEFAULT 0
      )
    ''');

    // 笔记表
    await db.execute('''
      CREATE TABLE $tableNotes (
        id TEXT PRIMARY KEY,
        notebook_id TEXT NOT NULL,
        title TEXT NOT NULL,
        content TEXT,
        created_at INTEGER,
        updated_at INTEGER,
        tags TEXT,
        linked_note_ids TEXT,
        FOREIGN KEY (notebook_id) REFERENCES $tableNotebooks (id) ON DELETE CASCADE
      )
    ''');

    // 笔记链接表
    await db.execute('''
      CREATE TABLE $tableNoteLinks (
        id TEXT PRIMARY KEY,
        source_note_id TEXT NOT NULL,
        target_note_id TEXT NOT NULL,
        created_at INTEGER,
        FOREIGN KEY (source_note_id) REFERENCES $tableNotes (id) ON DELETE CASCADE,
        FOREIGN KEY (target_note_id) REFERENCES $tableNotes (id) ON DELETE CASCADE
      )
    ''');

    // 创建索引
    await db.execute(
        'CREATE INDEX idx_memories_date ON $tableMemories(memory_date)');
    await db.execute(
        'CREATE INDEX idx_collection_items_collection ON $tableCollectionItems(collection_id)');
    await db.execute(
        'CREATE INDEX idx_collection_pages_item ON $tableCollectionItemPages(item_id)');
    await db.execute(
        'CREATE INDEX idx_notes_notebook ON $tableNotes(notebook_id)');
    await db.execute(
        'CREATE INDEX idx_note_links_source ON $tableNoteLinks(source_note_id)');
    await db.execute(
        'CREATE INDEX idx_note_links_target ON $tableNoteLinks(target_note_id)');
  }

  /// 数据库升级
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // 版本升级逻辑
  }

  /// 关闭数据库
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  /// 删除数据库
  Future<void> deleteDatabase() async {
    if (kIsWeb) {
      // Web平台只需关闭数据库，内存数据会自动清除
      await close();
      return;
    }

    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}

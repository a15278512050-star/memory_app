import 'package:shared_preferences/shared_preferences.dart';

/// 本地存储服务
class StorageService {
  static final StorageService _instance = StorageService._internal();
  static SharedPreferences? _prefs;

  factory StorageService() => _instance;

  StorageService._internal();

  /// 初始化
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// 获取实例
  SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('StorageService not initialized. Call init() first.');
    }
    return _prefs!;
  }

  // ==================== 用户昵称 ====================

  static const String _nicknameKey = 'user_nickname';
  static const String _defaultNickname = '旅人';

  /// 获取昵称
  String getNickname() {
    return prefs.getString(_nicknameKey) ?? _defaultNickname;
  }

  /// 保存昵称
  Future<bool> saveNickname(String nickname) async {
    if (nickname.trim().isEmpty) return false;
    return await prefs.setString(_nicknameKey, nickname.trim());
  }

  // ==================== 通用方法 ====================

  /// 获取字符串
  String? getString(String key) {
    return prefs.getString(key);
  }

  /// 保存字符串
  Future<bool> setString(String key, String value) async {
    return await prefs.setString(key, value);
  }

  /// 获取整数
  int? getInt(String key) {
    return prefs.getInt(key);
  }

  /// 保存整数
  Future<bool> setInt(String key, int value) async {
    return await prefs.setInt(key, value);
  }

  /// 获取布尔值
  bool? getBool(String key) {
    return prefs.getBool(key);
  }

  /// 保存布尔值
  Future<bool> setBool(String key, bool value) async {
    return await prefs.setBool(key, value);
  }

  /// 删除键
  Future<bool> remove(String key) async {
    return await prefs.remove(key);
  }

  /// 清空所有数据
  Future<bool> clear() async {
    return await prefs.clear();
  }
}

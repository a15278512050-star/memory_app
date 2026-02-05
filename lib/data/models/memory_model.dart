import 'package:freezed_annotation/freezed_annotation.dart';

part 'memory_model.freezed.dart';
part 'memory_model.g.dart';

/// 回忆数据模型
/// 用于前尘拾忆模块
@freezed
class Memory with _$Memory {
  const factory Memory({
    required String id,
    required String title,
    String? content,
    required DateTime memoryDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    @Default(0) int colorIndex,
    String? feeling,
    String? gain,
    String? message,
    @Default([]) List<String> imagePaths,
    String? videoPath,
    @Default(false) bool isFavorite,
  }) = _Memory;

  factory Memory.fromJson(Map<String, dynamic> json) =>
      _$MemoryFromJson(json);

  /// 创建新的回忆
  factory Memory.create({
    required String title,
    String? content,
    required DateTime memoryDate,
    int colorIndex = 0,
    String? feeling,
    String? gain,
    String? message,
    List<String>? imagePaths,
    String? videoPath,
  }) {
    return Memory(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      content: content,
      memoryDate: memoryDate,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      colorIndex: colorIndex,
      feeling: feeling,
      gain: gain,
      message: message,
      imagePaths: imagePaths ?? [],
      videoPath: videoPath,
    );
  }
}

/// 回忆排序方式
enum MemorySortOrder {
  dateDesc('时间倒序'),
  dateAsc('时间正序'),
  createdDesc('创建时间倒序'),
  createdAsc('创建时间正序');

  final String label;
  const MemorySortOrder(this.label);
}

/// 回忆筛选条件
class MemoryFilter {
  final DateTime? startDate;
  final DateTime? endDate;
  final List<int>? colorIndexes;
  final bool? isFavorite;
  final String? keyword;

  const MemoryFilter({
    this.startDate,
    this.endDate,
    this.colorIndexes,
    this.isFavorite,
    this.keyword,
  });

  MemoryFilter copyWith({
    DateTime? startDate,
    DateTime? endDate,
    List<int>? colorIndexes,
    bool? isFavorite,
    String? keyword,
  }) {
    return MemoryFilter(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      colorIndexes: colorIndexes ?? this.colorIndexes,
      isFavorite: isFavorite ?? this.isFavorite,
      keyword: keyword ?? this.keyword,
    );
  }
}

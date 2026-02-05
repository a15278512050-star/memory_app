import 'package:freezed_annotation/freezed_annotation.dart';

part 'collection_model.freezed.dart';
part 'collection_model.g.dart';

/// 收藏分类模型
/// 用于镜花缘忆模块
@freezed
class Collection with _$Collection {
  const factory Collection({
    required String id,
    required String name,
    String? description,
    String? coverImagePath,
    @Default(0) int colorIndex,
    DateTime? createdAt,
    DateTime? updatedAt,
    @Default(0) int itemCount,
  }) = _Collection;

  factory Collection.fromJson(Map<String, dynamic> json) =>
      _$CollectionFromJson(json);

  /// 创建新的分类
  factory Collection.create({
    required String name,
    String? description,
    String? coverImagePath,
    int colorIndex = 0,
  }) {
    return Collection(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      description: description,
      coverImagePath: coverImagePath,
      colorIndex: colorIndex,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}

/// 收藏项目模型
@freezed
class CollectionItem with _$CollectionItem {
  const factory CollectionItem({
    required String id,
    required String collectionId,
    required String title,
    String? description,
    String? imagePath,
    String? coverUrl,
    String? videoUrl,
    DateTime? createdAt,
    DateTime? addedAt,
    double? rating,
    @Default(0) int pageCount,
  }) = _CollectionItem;

  factory CollectionItem.fromJson(Map<String, dynamic> json) =>
      _$CollectionItemFromJson(json);

  /// 创建新的收藏项目
  factory CollectionItem.create({
    required String collectionId,
    required String title,
    String? description,
    String? imagePath,
    String? coverUrl,
    String? videoUrl,
    double? rating,
  }) {
    final now = DateTime.now();
    return CollectionItem(
      id: now.millisecondsSinceEpoch.toString(),
      collectionId: collectionId,
      title: title,
      description: description,
      imagePath: imagePath,
      coverUrl: coverUrl,
      videoUrl: videoUrl,
      createdAt: now,
      addedAt: now,
      rating: rating,
    );
  }
}

/// 收藏项目页面模型
@freezed
class CollectionItemPage with _$CollectionItemPage {
  const factory CollectionItemPage({
    required String id,
    required String itemId,
    required int pageIndex,
    @Default(0) int backgroundColorIndex,
    String? content,
    String? imagePath,
    String? videoPath,
    String? thought,
    DateTime? createdAt,
  }) = _CollectionItemPage;

  factory CollectionItemPage.fromJson(Map<String, dynamic> json) =>
      _$CollectionItemPageFromJson(json);

  /// 创建新页面
  factory CollectionItemPage.create({
    required String itemId,
    required int pageIndex,
    int backgroundColorIndex = 0,
    String? content,
    String? imagePath,
    String? videoPath,
    String? thought,
  }) {
    return CollectionItemPage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      itemId: itemId,
      pageIndex: pageIndex,
      backgroundColorIndex: backgroundColorIndex,
      content: content,
      imagePath: imagePath,
      videoPath: videoPath,
      thought: thought,
      createdAt: DateTime.now(),
    );
  }
}

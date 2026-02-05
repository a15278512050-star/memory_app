// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'collection_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CollectionImpl _$$CollectionImplFromJson(Map<String, dynamic> json) =>
    _$CollectionImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      coverImagePath: json['coverImagePath'] as String?,
      colorIndex: (json['colorIndex'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$CollectionImplToJson(_$CollectionImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'coverImagePath': instance.coverImagePath,
      'colorIndex': instance.colorIndex,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'itemCount': instance.itemCount,
    };

_$CollectionItemImpl _$$CollectionItemImplFromJson(Map<String, dynamic> json) =>
    _$CollectionItemImpl(
      id: json['id'] as String,
      collectionId: json['collectionId'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      imagePath: json['imagePath'] as String?,
      coverUrl: json['coverUrl'] as String?,
      videoUrl: json['videoUrl'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      addedAt: json['addedAt'] == null
          ? null
          : DateTime.parse(json['addedAt'] as String),
      rating: (json['rating'] as num?)?.toDouble(),
      pageCount: (json['pageCount'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$CollectionItemImplToJson(
        _$CollectionItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'collectionId': instance.collectionId,
      'title': instance.title,
      'description': instance.description,
      'imagePath': instance.imagePath,
      'coverUrl': instance.coverUrl,
      'videoUrl': instance.videoUrl,
      'createdAt': instance.createdAt?.toIso8601String(),
      'addedAt': instance.addedAt?.toIso8601String(),
      'rating': instance.rating,
      'pageCount': instance.pageCount,
    };

_$CollectionItemPageImpl _$$CollectionItemPageImplFromJson(
        Map<String, dynamic> json) =>
    _$CollectionItemPageImpl(
      id: json['id'] as String,
      itemId: json['itemId'] as String,
      pageIndex: (json['pageIndex'] as num).toInt(),
      backgroundColorIndex:
          (json['backgroundColorIndex'] as num?)?.toInt() ?? 0,
      content: json['content'] as String?,
      imagePath: json['imagePath'] as String?,
      videoPath: json['videoPath'] as String?,
      thought: json['thought'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$CollectionItemPageImplToJson(
        _$CollectionItemPageImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'itemId': instance.itemId,
      'pageIndex': instance.pageIndex,
      'backgroundColorIndex': instance.backgroundColorIndex,
      'content': instance.content,
      'imagePath': instance.imagePath,
      'videoPath': instance.videoPath,
      'thought': instance.thought,
      'createdAt': instance.createdAt?.toIso8601String(),
    };

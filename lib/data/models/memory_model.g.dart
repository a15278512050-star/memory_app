// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MemoryImpl _$$MemoryImplFromJson(Map<String, dynamic> json) => _$MemoryImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String?,
      memoryDate: DateTime.parse(json['memoryDate'] as String),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      colorIndex: (json['colorIndex'] as num?)?.toInt() ?? 0,
      feeling: json['feeling'] as String?,
      gain: json['gain'] as String?,
      message: json['message'] as String?,
      imagePaths: (json['imagePaths'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      videoPath: json['videoPath'] as String?,
      isFavorite: json['isFavorite'] as bool? ?? false,
    );

Map<String, dynamic> _$$MemoryImplToJson(_$MemoryImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'content': instance.content,
      'memoryDate': instance.memoryDate.toIso8601String(),
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'colorIndex': instance.colorIndex,
      'feeling': instance.feeling,
      'gain': instance.gain,
      'message': instance.message,
      'imagePaths': instance.imagePaths,
      'videoPath': instance.videoPath,
      'isFavorite': instance.isFavorite,
    };

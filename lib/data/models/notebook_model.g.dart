// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notebook_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$NotebookImpl _$$NotebookImplFromJson(Map<String, dynamic> json) =>
    _$NotebookImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      coverImagePath: json['coverImagePath'] as String?,
      colorIndex: (json['colorIndex'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      noteCount: (json['noteCount'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$NotebookImplToJson(_$NotebookImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'coverImagePath': instance.coverImagePath,
      'colorIndex': instance.colorIndex,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'noteCount': instance.noteCount,
    };

_$NoteImpl _$$NoteImplFromJson(Map<String, dynamic> json) => _$NoteImpl(
      id: json['id'] as String,
      notebookId: json['notebookId'] as String,
      title: json['title'] as String,
      content: json['content'] as String?,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              const [],
      linkedNoteIds: (json['linkedNoteIds'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$NoteImplToJson(_$NoteImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'notebookId': instance.notebookId,
      'title': instance.title,
      'content': instance.content,
      'createdAt': instance.createdAt?.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'tags': instance.tags,
      'linkedNoteIds': instance.linkedNoteIds,
    };

_$NoteLinkImpl _$$NoteLinkImplFromJson(Map<String, dynamic> json) =>
    _$NoteLinkImpl(
      id: json['id'] as String,
      sourceNoteId: json['sourceNoteId'] as String,
      targetNoteId: json['targetNoteId'] as String,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$NoteLinkImplToJson(_$NoteLinkImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sourceNoteId': instance.sourceNoteId,
      'targetNoteId': instance.targetNoteId,
      'createdAt': instance.createdAt?.toIso8601String(),
    };

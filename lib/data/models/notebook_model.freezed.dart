// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notebook_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Notebook _$NotebookFromJson(Map<String, dynamic> json) {
  return _Notebook.fromJson(json);
}

/// @nodoc
mixin _$Notebook {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  String? get coverImagePath => throw _privateConstructorUsedError;
  int get colorIndex => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;
  int get noteCount => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $NotebookCopyWith<Notebook> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NotebookCopyWith<$Res> {
  factory $NotebookCopyWith(Notebook value, $Res Function(Notebook) then) =
      _$NotebookCopyWithImpl<$Res, Notebook>;
  @useResult
  $Res call(
      {String id,
      String title,
      String? description,
      String? coverImagePath,
      int colorIndex,
      DateTime? createdAt,
      DateTime? updatedAt,
      int noteCount});
}

/// @nodoc
class _$NotebookCopyWithImpl<$Res, $Val extends Notebook>
    implements $NotebookCopyWith<$Res> {
  _$NotebookCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = freezed,
    Object? coverImagePath = freezed,
    Object? colorIndex = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? noteCount = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      coverImagePath: freezed == coverImagePath
          ? _value.coverImagePath
          : coverImagePath // ignore: cast_nullable_to_non_nullable
              as String?,
      colorIndex: null == colorIndex
          ? _value.colorIndex
          : colorIndex // ignore: cast_nullable_to_non_nullable
              as int,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      noteCount: null == noteCount
          ? _value.noteCount
          : noteCount // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$NotebookImplCopyWith<$Res>
    implements $NotebookCopyWith<$Res> {
  factory _$$NotebookImplCopyWith(
          _$NotebookImpl value, $Res Function(_$NotebookImpl) then) =
      __$$NotebookImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String title,
      String? description,
      String? coverImagePath,
      int colorIndex,
      DateTime? createdAt,
      DateTime? updatedAt,
      int noteCount});
}

/// @nodoc
class __$$NotebookImplCopyWithImpl<$Res>
    extends _$NotebookCopyWithImpl<$Res, _$NotebookImpl>
    implements _$$NotebookImplCopyWith<$Res> {
  __$$NotebookImplCopyWithImpl(
      _$NotebookImpl _value, $Res Function(_$NotebookImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = freezed,
    Object? coverImagePath = freezed,
    Object? colorIndex = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? noteCount = null,
  }) {
    return _then(_$NotebookImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      coverImagePath: freezed == coverImagePath
          ? _value.coverImagePath
          : coverImagePath // ignore: cast_nullable_to_non_nullable
              as String?,
      colorIndex: null == colorIndex
          ? _value.colorIndex
          : colorIndex // ignore: cast_nullable_to_non_nullable
              as int,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      noteCount: null == noteCount
          ? _value.noteCount
          : noteCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$NotebookImpl implements _Notebook {
  const _$NotebookImpl(
      {required this.id,
      required this.title,
      this.description,
      this.coverImagePath,
      this.colorIndex = 0,
      this.createdAt,
      this.updatedAt,
      this.noteCount = 0});

  factory _$NotebookImpl.fromJson(Map<String, dynamic> json) =>
      _$$NotebookImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String? description;
  @override
  final String? coverImagePath;
  @override
  @JsonKey()
  final int colorIndex;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;
  @override
  @JsonKey()
  final int noteCount;

  @override
  String toString() {
    return 'Notebook(id: $id, title: $title, description: $description, coverImagePath: $coverImagePath, colorIndex: $colorIndex, createdAt: $createdAt, updatedAt: $updatedAt, noteCount: $noteCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotebookImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.coverImagePath, coverImagePath) ||
                other.coverImagePath == coverImagePath) &&
            (identical(other.colorIndex, colorIndex) ||
                other.colorIndex == colorIndex) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.noteCount, noteCount) ||
                other.noteCount == noteCount));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, id, title, description,
      coverImagePath, colorIndex, createdAt, updatedAt, noteCount);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NotebookImplCopyWith<_$NotebookImpl> get copyWith =>
      __$$NotebookImplCopyWithImpl<_$NotebookImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$NotebookImplToJson(
      this,
    );
  }
}

abstract class _Notebook implements Notebook {
  const factory _Notebook(
      {required final String id,
      required final String title,
      final String? description,
      final String? coverImagePath,
      final int colorIndex,
      final DateTime? createdAt,
      final DateTime? updatedAt,
      final int noteCount}) = _$NotebookImpl;

  factory _Notebook.fromJson(Map<String, dynamic> json) =
      _$NotebookImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String? get description;
  @override
  String? get coverImagePath;
  @override
  int get colorIndex;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;
  @override
  int get noteCount;
  @override
  @JsonKey(ignore: true)
  _$$NotebookImplCopyWith<_$NotebookImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Note _$NoteFromJson(Map<String, dynamic> json) {
  return _Note.fromJson(json);
}

/// @nodoc
mixin _$Note {
  String get id => throw _privateConstructorUsedError;
  String get notebookId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get content => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;
  List<String> get tags => throw _privateConstructorUsedError;
  List<String> get linkedNoteIds => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $NoteCopyWith<Note> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NoteCopyWith<$Res> {
  factory $NoteCopyWith(Note value, $Res Function(Note) then) =
      _$NoteCopyWithImpl<$Res, Note>;
  @useResult
  $Res call(
      {String id,
      String notebookId,
      String title,
      String? content,
      DateTime? createdAt,
      DateTime? updatedAt,
      List<String> tags,
      List<String> linkedNoteIds});
}

/// @nodoc
class _$NoteCopyWithImpl<$Res, $Val extends Note>
    implements $NoteCopyWith<$Res> {
  _$NoteCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? notebookId = null,
    Object? title = null,
    Object? content = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? tags = null,
    Object? linkedNoteIds = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      notebookId: null == notebookId
          ? _value.notebookId
          : notebookId // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      content: freezed == content
          ? _value.content
          : content // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      tags: null == tags
          ? _value.tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>,
      linkedNoteIds: null == linkedNoteIds
          ? _value.linkedNoteIds
          : linkedNoteIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$NoteImplCopyWith<$Res> implements $NoteCopyWith<$Res> {
  factory _$$NoteImplCopyWith(
          _$NoteImpl value, $Res Function(_$NoteImpl) then) =
      __$$NoteImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String notebookId,
      String title,
      String? content,
      DateTime? createdAt,
      DateTime? updatedAt,
      List<String> tags,
      List<String> linkedNoteIds});
}

/// @nodoc
class __$$NoteImplCopyWithImpl<$Res>
    extends _$NoteCopyWithImpl<$Res, _$NoteImpl>
    implements _$$NoteImplCopyWith<$Res> {
  __$$NoteImplCopyWithImpl(_$NoteImpl _value, $Res Function(_$NoteImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? notebookId = null,
    Object? title = null,
    Object? content = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? tags = null,
    Object? linkedNoteIds = null,
  }) {
    return _then(_$NoteImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      notebookId: null == notebookId
          ? _value.notebookId
          : notebookId // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      content: freezed == content
          ? _value.content
          : content // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      tags: null == tags
          ? _value._tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>,
      linkedNoteIds: null == linkedNoteIds
          ? _value._linkedNoteIds
          : linkedNoteIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$NoteImpl implements _Note {
  const _$NoteImpl(
      {required this.id,
      required this.notebookId,
      required this.title,
      this.content,
      this.createdAt,
      this.updatedAt,
      final List<String> tags = const [],
      final List<String> linkedNoteIds = const []})
      : _tags = tags,
        _linkedNoteIds = linkedNoteIds;

  factory _$NoteImpl.fromJson(Map<String, dynamic> json) =>
      _$$NoteImplFromJson(json);

  @override
  final String id;
  @override
  final String notebookId;
  @override
  final String title;
  @override
  final String? content;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;
  final List<String> _tags;
  @override
  @JsonKey()
  List<String> get tags {
    if (_tags is EqualUnmodifiableListView) return _tags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tags);
  }

  final List<String> _linkedNoteIds;
  @override
  @JsonKey()
  List<String> get linkedNoteIds {
    if (_linkedNoteIds is EqualUnmodifiableListView) return _linkedNoteIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_linkedNoteIds);
  }

  @override
  String toString() {
    return 'Note(id: $id, notebookId: $notebookId, title: $title, content: $content, createdAt: $createdAt, updatedAt: $updatedAt, tags: $tags, linkedNoteIds: $linkedNoteIds)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NoteImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.notebookId, notebookId) ||
                other.notebookId == notebookId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            const DeepCollectionEquality().equals(other._tags, _tags) &&
            const DeepCollectionEquality()
                .equals(other._linkedNoteIds, _linkedNoteIds));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      notebookId,
      title,
      content,
      createdAt,
      updatedAt,
      const DeepCollectionEquality().hash(_tags),
      const DeepCollectionEquality().hash(_linkedNoteIds));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NoteImplCopyWith<_$NoteImpl> get copyWith =>
      __$$NoteImplCopyWithImpl<_$NoteImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$NoteImplToJson(
      this,
    );
  }
}

abstract class _Note implements Note {
  const factory _Note(
      {required final String id,
      required final String notebookId,
      required final String title,
      final String? content,
      final DateTime? createdAt,
      final DateTime? updatedAt,
      final List<String> tags,
      final List<String> linkedNoteIds}) = _$NoteImpl;

  factory _Note.fromJson(Map<String, dynamic> json) = _$NoteImpl.fromJson;

  @override
  String get id;
  @override
  String get notebookId;
  @override
  String get title;
  @override
  String? get content;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;
  @override
  List<String> get tags;
  @override
  List<String> get linkedNoteIds;
  @override
  @JsonKey(ignore: true)
  _$$NoteImplCopyWith<_$NoteImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

NoteLink _$NoteLinkFromJson(Map<String, dynamic> json) {
  return _NoteLink.fromJson(json);
}

/// @nodoc
mixin _$NoteLink {
  String get id => throw _privateConstructorUsedError;
  String get sourceNoteId => throw _privateConstructorUsedError;
  String get targetNoteId => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $NoteLinkCopyWith<NoteLink> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NoteLinkCopyWith<$Res> {
  factory $NoteLinkCopyWith(NoteLink value, $Res Function(NoteLink) then) =
      _$NoteLinkCopyWithImpl<$Res, NoteLink>;
  @useResult
  $Res call(
      {String id,
      String sourceNoteId,
      String targetNoteId,
      DateTime? createdAt});
}

/// @nodoc
class _$NoteLinkCopyWithImpl<$Res, $Val extends NoteLink>
    implements $NoteLinkCopyWith<$Res> {
  _$NoteLinkCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? sourceNoteId = null,
    Object? targetNoteId = null,
    Object? createdAt = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      sourceNoteId: null == sourceNoteId
          ? _value.sourceNoteId
          : sourceNoteId // ignore: cast_nullable_to_non_nullable
              as String,
      targetNoteId: null == targetNoteId
          ? _value.targetNoteId
          : targetNoteId // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$NoteLinkImplCopyWith<$Res>
    implements $NoteLinkCopyWith<$Res> {
  factory _$$NoteLinkImplCopyWith(
          _$NoteLinkImpl value, $Res Function(_$NoteLinkImpl) then) =
      __$$NoteLinkImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String sourceNoteId,
      String targetNoteId,
      DateTime? createdAt});
}

/// @nodoc
class __$$NoteLinkImplCopyWithImpl<$Res>
    extends _$NoteLinkCopyWithImpl<$Res, _$NoteLinkImpl>
    implements _$$NoteLinkImplCopyWith<$Res> {
  __$$NoteLinkImplCopyWithImpl(
      _$NoteLinkImpl _value, $Res Function(_$NoteLinkImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? sourceNoteId = null,
    Object? targetNoteId = null,
    Object? createdAt = freezed,
  }) {
    return _then(_$NoteLinkImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      sourceNoteId: null == sourceNoteId
          ? _value.sourceNoteId
          : sourceNoteId // ignore: cast_nullable_to_non_nullable
              as String,
      targetNoteId: null == targetNoteId
          ? _value.targetNoteId
          : targetNoteId // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$NoteLinkImpl implements _NoteLink {
  const _$NoteLinkImpl(
      {required this.id,
      required this.sourceNoteId,
      required this.targetNoteId,
      this.createdAt});

  factory _$NoteLinkImpl.fromJson(Map<String, dynamic> json) =>
      _$$NoteLinkImplFromJson(json);

  @override
  final String id;
  @override
  final String sourceNoteId;
  @override
  final String targetNoteId;
  @override
  final DateTime? createdAt;

  @override
  String toString() {
    return 'NoteLink(id: $id, sourceNoteId: $sourceNoteId, targetNoteId: $targetNoteId, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NoteLinkImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.sourceNoteId, sourceNoteId) ||
                other.sourceNoteId == sourceNoteId) &&
            (identical(other.targetNoteId, targetNoteId) ||
                other.targetNoteId == targetNoteId) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, sourceNoteId, targetNoteId, createdAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NoteLinkImplCopyWith<_$NoteLinkImpl> get copyWith =>
      __$$NoteLinkImplCopyWithImpl<_$NoteLinkImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$NoteLinkImplToJson(
      this,
    );
  }
}

abstract class _NoteLink implements NoteLink {
  const factory _NoteLink(
      {required final String id,
      required final String sourceNoteId,
      required final String targetNoteId,
      final DateTime? createdAt}) = _$NoteLinkImpl;

  factory _NoteLink.fromJson(Map<String, dynamic> json) =
      _$NoteLinkImpl.fromJson;

  @override
  String get id;
  @override
  String get sourceNoteId;
  @override
  String get targetNoteId;
  @override
  DateTime? get createdAt;
  @override
  @JsonKey(ignore: true)
  _$$NoteLinkImplCopyWith<_$NoteLinkImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

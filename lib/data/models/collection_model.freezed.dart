// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'collection_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Collection _$CollectionFromJson(Map<String, dynamic> json) {
  return _Collection.fromJson(json);
}

/// @nodoc
mixin _$Collection {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  String? get coverImagePath => throw _privateConstructorUsedError;
  int get colorIndex => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;
  int get itemCount => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $CollectionCopyWith<Collection> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CollectionCopyWith<$Res> {
  factory $CollectionCopyWith(
          Collection value, $Res Function(Collection) then) =
      _$CollectionCopyWithImpl<$Res, Collection>;
  @useResult
  $Res call(
      {String id,
      String name,
      String? description,
      String? coverImagePath,
      int colorIndex,
      DateTime? createdAt,
      DateTime? updatedAt,
      int itemCount});
}

/// @nodoc
class _$CollectionCopyWithImpl<$Res, $Val extends Collection>
    implements $CollectionCopyWith<$Res> {
  _$CollectionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = freezed,
    Object? coverImagePath = freezed,
    Object? colorIndex = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? itemCount = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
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
      itemCount: null == itemCount
          ? _value.itemCount
          : itemCount // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CollectionImplCopyWith<$Res>
    implements $CollectionCopyWith<$Res> {
  factory _$$CollectionImplCopyWith(
          _$CollectionImpl value, $Res Function(_$CollectionImpl) then) =
      __$$CollectionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String? description,
      String? coverImagePath,
      int colorIndex,
      DateTime? createdAt,
      DateTime? updatedAt,
      int itemCount});
}

/// @nodoc
class __$$CollectionImplCopyWithImpl<$Res>
    extends _$CollectionCopyWithImpl<$Res, _$CollectionImpl>
    implements _$$CollectionImplCopyWith<$Res> {
  __$$CollectionImplCopyWithImpl(
      _$CollectionImpl _value, $Res Function(_$CollectionImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = freezed,
    Object? coverImagePath = freezed,
    Object? colorIndex = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? itemCount = null,
  }) {
    return _then(_$CollectionImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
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
      itemCount: null == itemCount
          ? _value.itemCount
          : itemCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CollectionImpl implements _Collection {
  const _$CollectionImpl(
      {required this.id,
      required this.name,
      this.description,
      this.coverImagePath,
      this.colorIndex = 0,
      this.createdAt,
      this.updatedAt,
      this.itemCount = 0});

  factory _$CollectionImpl.fromJson(Map<String, dynamic> json) =>
      _$$CollectionImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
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
  final int itemCount;

  @override
  String toString() {
    return 'Collection(id: $id, name: $name, description: $description, coverImagePath: $coverImagePath, colorIndex: $colorIndex, createdAt: $createdAt, updatedAt: $updatedAt, itemCount: $itemCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CollectionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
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
            (identical(other.itemCount, itemCount) ||
                other.itemCount == itemCount));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, description,
      coverImagePath, colorIndex, createdAt, updatedAt, itemCount);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$CollectionImplCopyWith<_$CollectionImpl> get copyWith =>
      __$$CollectionImplCopyWithImpl<_$CollectionImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CollectionImplToJson(
      this,
    );
  }
}

abstract class _Collection implements Collection {
  const factory _Collection(
      {required final String id,
      required final String name,
      final String? description,
      final String? coverImagePath,
      final int colorIndex,
      final DateTime? createdAt,
      final DateTime? updatedAt,
      final int itemCount}) = _$CollectionImpl;

  factory _Collection.fromJson(Map<String, dynamic> json) =
      _$CollectionImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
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
  int get itemCount;
  @override
  @JsonKey(ignore: true)
  _$$CollectionImplCopyWith<_$CollectionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

CollectionItem _$CollectionItemFromJson(Map<String, dynamic> json) {
  return _CollectionItem.fromJson(json);
}

/// @nodoc
mixin _$CollectionItem {
  String get id => throw _privateConstructorUsedError;
  String get collectionId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  String? get imagePath => throw _privateConstructorUsedError;
  String? get coverUrl => throw _privateConstructorUsedError;
  String? get videoUrl => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get addedAt => throw _privateConstructorUsedError;
  double? get rating => throw _privateConstructorUsedError;
  int get pageCount => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $CollectionItemCopyWith<CollectionItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CollectionItemCopyWith<$Res> {
  factory $CollectionItemCopyWith(
          CollectionItem value, $Res Function(CollectionItem) then) =
      _$CollectionItemCopyWithImpl<$Res, CollectionItem>;
  @useResult
  $Res call(
      {String id,
      String collectionId,
      String title,
      String? description,
      String? imagePath,
      String? coverUrl,
      String? videoUrl,
      DateTime? createdAt,
      DateTime? addedAt,
      double? rating,
      int pageCount});
}

/// @nodoc
class _$CollectionItemCopyWithImpl<$Res, $Val extends CollectionItem>
    implements $CollectionItemCopyWith<$Res> {
  _$CollectionItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? collectionId = null,
    Object? title = null,
    Object? description = freezed,
    Object? imagePath = freezed,
    Object? coverUrl = freezed,
    Object? videoUrl = freezed,
    Object? createdAt = freezed,
    Object? addedAt = freezed,
    Object? rating = freezed,
    Object? pageCount = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      collectionId: null == collectionId
          ? _value.collectionId
          : collectionId // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      imagePath: freezed == imagePath
          ? _value.imagePath
          : imagePath // ignore: cast_nullable_to_non_nullable
              as String?,
      coverUrl: freezed == coverUrl
          ? _value.coverUrl
          : coverUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      videoUrl: freezed == videoUrl
          ? _value.videoUrl
          : videoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      addedAt: freezed == addedAt
          ? _value.addedAt
          : addedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      rating: freezed == rating
          ? _value.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as double?,
      pageCount: null == pageCount
          ? _value.pageCount
          : pageCount // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CollectionItemImplCopyWith<$Res>
    implements $CollectionItemCopyWith<$Res> {
  factory _$$CollectionItemImplCopyWith(_$CollectionItemImpl value,
          $Res Function(_$CollectionItemImpl) then) =
      __$$CollectionItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String collectionId,
      String title,
      String? description,
      String? imagePath,
      String? coverUrl,
      String? videoUrl,
      DateTime? createdAt,
      DateTime? addedAt,
      double? rating,
      int pageCount});
}

/// @nodoc
class __$$CollectionItemImplCopyWithImpl<$Res>
    extends _$CollectionItemCopyWithImpl<$Res, _$CollectionItemImpl>
    implements _$$CollectionItemImplCopyWith<$Res> {
  __$$CollectionItemImplCopyWithImpl(
      _$CollectionItemImpl _value, $Res Function(_$CollectionItemImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? collectionId = null,
    Object? title = null,
    Object? description = freezed,
    Object? imagePath = freezed,
    Object? coverUrl = freezed,
    Object? videoUrl = freezed,
    Object? createdAt = freezed,
    Object? addedAt = freezed,
    Object? rating = freezed,
    Object? pageCount = null,
  }) {
    return _then(_$CollectionItemImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      collectionId: null == collectionId
          ? _value.collectionId
          : collectionId // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      imagePath: freezed == imagePath
          ? _value.imagePath
          : imagePath // ignore: cast_nullable_to_non_nullable
              as String?,
      coverUrl: freezed == coverUrl
          ? _value.coverUrl
          : coverUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      videoUrl: freezed == videoUrl
          ? _value.videoUrl
          : videoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      addedAt: freezed == addedAt
          ? _value.addedAt
          : addedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      rating: freezed == rating
          ? _value.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as double?,
      pageCount: null == pageCount
          ? _value.pageCount
          : pageCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CollectionItemImpl implements _CollectionItem {
  const _$CollectionItemImpl(
      {required this.id,
      required this.collectionId,
      required this.title,
      this.description,
      this.imagePath,
      this.coverUrl,
      this.videoUrl,
      this.createdAt,
      this.addedAt,
      this.rating,
      this.pageCount = 0});

  factory _$CollectionItemImpl.fromJson(Map<String, dynamic> json) =>
      _$$CollectionItemImplFromJson(json);

  @override
  final String id;
  @override
  final String collectionId;
  @override
  final String title;
  @override
  final String? description;
  @override
  final String? imagePath;
  @override
  final String? coverUrl;
  @override
  final String? videoUrl;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? addedAt;
  @override
  final double? rating;
  @override
  @JsonKey()
  final int pageCount;

  @override
  String toString() {
    return 'CollectionItem(id: $id, collectionId: $collectionId, title: $title, description: $description, imagePath: $imagePath, coverUrl: $coverUrl, videoUrl: $videoUrl, createdAt: $createdAt, addedAt: $addedAt, rating: $rating, pageCount: $pageCount)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CollectionItemImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.collectionId, collectionId) ||
                other.collectionId == collectionId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.imagePath, imagePath) ||
                other.imagePath == imagePath) &&
            (identical(other.coverUrl, coverUrl) ||
                other.coverUrl == coverUrl) &&
            (identical(other.videoUrl, videoUrl) ||
                other.videoUrl == videoUrl) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.addedAt, addedAt) || other.addedAt == addedAt) &&
            (identical(other.rating, rating) || other.rating == rating) &&
            (identical(other.pageCount, pageCount) ||
                other.pageCount == pageCount));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      collectionId,
      title,
      description,
      imagePath,
      coverUrl,
      videoUrl,
      createdAt,
      addedAt,
      rating,
      pageCount);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$CollectionItemImplCopyWith<_$CollectionItemImpl> get copyWith =>
      __$$CollectionItemImplCopyWithImpl<_$CollectionItemImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CollectionItemImplToJson(
      this,
    );
  }
}

abstract class _CollectionItem implements CollectionItem {
  const factory _CollectionItem(
      {required final String id,
      required final String collectionId,
      required final String title,
      final String? description,
      final String? imagePath,
      final String? coverUrl,
      final String? videoUrl,
      final DateTime? createdAt,
      final DateTime? addedAt,
      final double? rating,
      final int pageCount}) = _$CollectionItemImpl;

  factory _CollectionItem.fromJson(Map<String, dynamic> json) =
      _$CollectionItemImpl.fromJson;

  @override
  String get id;
  @override
  String get collectionId;
  @override
  String get title;
  @override
  String? get description;
  @override
  String? get imagePath;
  @override
  String? get coverUrl;
  @override
  String? get videoUrl;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get addedAt;
  @override
  double? get rating;
  @override
  int get pageCount;
  @override
  @JsonKey(ignore: true)
  _$$CollectionItemImplCopyWith<_$CollectionItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

CollectionItemPage _$CollectionItemPageFromJson(Map<String, dynamic> json) {
  return _CollectionItemPage.fromJson(json);
}

/// @nodoc
mixin _$CollectionItemPage {
  String get id => throw _privateConstructorUsedError;
  String get itemId => throw _privateConstructorUsedError;
  int get pageIndex => throw _privateConstructorUsedError;
  int get backgroundColorIndex => throw _privateConstructorUsedError;
  String? get content => throw _privateConstructorUsedError;
  String? get imagePath => throw _privateConstructorUsedError;
  String? get videoPath => throw _privateConstructorUsedError;
  String? get thought => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $CollectionItemPageCopyWith<CollectionItemPage> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CollectionItemPageCopyWith<$Res> {
  factory $CollectionItemPageCopyWith(
          CollectionItemPage value, $Res Function(CollectionItemPage) then) =
      _$CollectionItemPageCopyWithImpl<$Res, CollectionItemPage>;
  @useResult
  $Res call(
      {String id,
      String itemId,
      int pageIndex,
      int backgroundColorIndex,
      String? content,
      String? imagePath,
      String? videoPath,
      String? thought,
      DateTime? createdAt});
}

/// @nodoc
class _$CollectionItemPageCopyWithImpl<$Res, $Val extends CollectionItemPage>
    implements $CollectionItemPageCopyWith<$Res> {
  _$CollectionItemPageCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? itemId = null,
    Object? pageIndex = null,
    Object? backgroundColorIndex = null,
    Object? content = freezed,
    Object? imagePath = freezed,
    Object? videoPath = freezed,
    Object? thought = freezed,
    Object? createdAt = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      itemId: null == itemId
          ? _value.itemId
          : itemId // ignore: cast_nullable_to_non_nullable
              as String,
      pageIndex: null == pageIndex
          ? _value.pageIndex
          : pageIndex // ignore: cast_nullable_to_non_nullable
              as int,
      backgroundColorIndex: null == backgroundColorIndex
          ? _value.backgroundColorIndex
          : backgroundColorIndex // ignore: cast_nullable_to_non_nullable
              as int,
      content: freezed == content
          ? _value.content
          : content // ignore: cast_nullable_to_non_nullable
              as String?,
      imagePath: freezed == imagePath
          ? _value.imagePath
          : imagePath // ignore: cast_nullable_to_non_nullable
              as String?,
      videoPath: freezed == videoPath
          ? _value.videoPath
          : videoPath // ignore: cast_nullable_to_non_nullable
              as String?,
      thought: freezed == thought
          ? _value.thought
          : thought // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CollectionItemPageImplCopyWith<$Res>
    implements $CollectionItemPageCopyWith<$Res> {
  factory _$$CollectionItemPageImplCopyWith(_$CollectionItemPageImpl value,
          $Res Function(_$CollectionItemPageImpl) then) =
      __$$CollectionItemPageImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String itemId,
      int pageIndex,
      int backgroundColorIndex,
      String? content,
      String? imagePath,
      String? videoPath,
      String? thought,
      DateTime? createdAt});
}

/// @nodoc
class __$$CollectionItemPageImplCopyWithImpl<$Res>
    extends _$CollectionItemPageCopyWithImpl<$Res, _$CollectionItemPageImpl>
    implements _$$CollectionItemPageImplCopyWith<$Res> {
  __$$CollectionItemPageImplCopyWithImpl(_$CollectionItemPageImpl _value,
      $Res Function(_$CollectionItemPageImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? itemId = null,
    Object? pageIndex = null,
    Object? backgroundColorIndex = null,
    Object? content = freezed,
    Object? imagePath = freezed,
    Object? videoPath = freezed,
    Object? thought = freezed,
    Object? createdAt = freezed,
  }) {
    return _then(_$CollectionItemPageImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      itemId: null == itemId
          ? _value.itemId
          : itemId // ignore: cast_nullable_to_non_nullable
              as String,
      pageIndex: null == pageIndex
          ? _value.pageIndex
          : pageIndex // ignore: cast_nullable_to_non_nullable
              as int,
      backgroundColorIndex: null == backgroundColorIndex
          ? _value.backgroundColorIndex
          : backgroundColorIndex // ignore: cast_nullable_to_non_nullable
              as int,
      content: freezed == content
          ? _value.content
          : content // ignore: cast_nullable_to_non_nullable
              as String?,
      imagePath: freezed == imagePath
          ? _value.imagePath
          : imagePath // ignore: cast_nullable_to_non_nullable
              as String?,
      videoPath: freezed == videoPath
          ? _value.videoPath
          : videoPath // ignore: cast_nullable_to_non_nullable
              as String?,
      thought: freezed == thought
          ? _value.thought
          : thought // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CollectionItemPageImpl implements _CollectionItemPage {
  const _$CollectionItemPageImpl(
      {required this.id,
      required this.itemId,
      required this.pageIndex,
      this.backgroundColorIndex = 0,
      this.content,
      this.imagePath,
      this.videoPath,
      this.thought,
      this.createdAt});

  factory _$CollectionItemPageImpl.fromJson(Map<String, dynamic> json) =>
      _$$CollectionItemPageImplFromJson(json);

  @override
  final String id;
  @override
  final String itemId;
  @override
  final int pageIndex;
  @override
  @JsonKey()
  final int backgroundColorIndex;
  @override
  final String? content;
  @override
  final String? imagePath;
  @override
  final String? videoPath;
  @override
  final String? thought;
  @override
  final DateTime? createdAt;

  @override
  String toString() {
    return 'CollectionItemPage(id: $id, itemId: $itemId, pageIndex: $pageIndex, backgroundColorIndex: $backgroundColorIndex, content: $content, imagePath: $imagePath, videoPath: $videoPath, thought: $thought, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CollectionItemPageImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.itemId, itemId) || other.itemId == itemId) &&
            (identical(other.pageIndex, pageIndex) ||
                other.pageIndex == pageIndex) &&
            (identical(other.backgroundColorIndex, backgroundColorIndex) ||
                other.backgroundColorIndex == backgroundColorIndex) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.imagePath, imagePath) ||
                other.imagePath == imagePath) &&
            (identical(other.videoPath, videoPath) ||
                other.videoPath == videoPath) &&
            (identical(other.thought, thought) || other.thought == thought) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, id, itemId, pageIndex,
      backgroundColorIndex, content, imagePath, videoPath, thought, createdAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$CollectionItemPageImplCopyWith<_$CollectionItemPageImpl> get copyWith =>
      __$$CollectionItemPageImplCopyWithImpl<_$CollectionItemPageImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CollectionItemPageImplToJson(
      this,
    );
  }
}

abstract class _CollectionItemPage implements CollectionItemPage {
  const factory _CollectionItemPage(
      {required final String id,
      required final String itemId,
      required final int pageIndex,
      final int backgroundColorIndex,
      final String? content,
      final String? imagePath,
      final String? videoPath,
      final String? thought,
      final DateTime? createdAt}) = _$CollectionItemPageImpl;

  factory _CollectionItemPage.fromJson(Map<String, dynamic> json) =
      _$CollectionItemPageImpl.fromJson;

  @override
  String get id;
  @override
  String get itemId;
  @override
  int get pageIndex;
  @override
  int get backgroundColorIndex;
  @override
  String? get content;
  @override
  String? get imagePath;
  @override
  String? get videoPath;
  @override
  String? get thought;
  @override
  DateTime? get createdAt;
  @override
  @JsonKey(ignore: true)
  _$$CollectionItemPageImplCopyWith<_$CollectionItemPageImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

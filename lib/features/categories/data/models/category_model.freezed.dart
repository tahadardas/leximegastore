// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'category_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$CategoryModel {
  int get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String? get slug => throw _privateConstructorUsedError;

  /// Category image URL (optional).
  String? get image => throw _privateConstructorUsedError;

  /// Number of products in this category.
  int get count => throw _privateConstructorUsedError;

  /// Parent category term id (0 means main category).
  int get parentId => throw _privateConstructorUsedError;

  /// Number of direct child categories if provided by API.
  int get childrenCount => throw _privateConstructorUsedError;

  /// Custom sort order.
  int get sortOrder => throw _privateConstructorUsedError;

  /// Custom background color for circle on home screen.
  String? get backgroundColor => throw _privateConstructorUsedError;

  /// Custom background color for inner circle (behind icon/image) on home screen.
  String? get circleBackgroundColor => throw _privateConstructorUsedError;

  /// Custom accent color for icon/text on home screen.
  String? get accentColor => throw _privateConstructorUsedError;

  /// Custom card background color.
  String? get cardBackgroundColor => throw _privateConstructorUsedError;

  /// Custom text color.
  String? get textColor => throw _privateConstructorUsedError;

  /// Custom card border color.
  String? get borderColor => throw _privateConstructorUsedError;

  /// Create a copy of CategoryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CategoryModelCopyWith<CategoryModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CategoryModelCopyWith<$Res> {
  factory $CategoryModelCopyWith(
    CategoryModel value,
    $Res Function(CategoryModel) then,
  ) = _$CategoryModelCopyWithImpl<$Res, CategoryModel>;
  @useResult
  $Res call({
    int id,
    String name,
    String? slug,
    String? image,
    int count,
    int parentId,
    int childrenCount,
    int sortOrder,
    String? backgroundColor,
    String? circleBackgroundColor,
    String? accentColor,
    String? cardBackgroundColor,
    String? textColor,
    String? borderColor,
  });
}

/// @nodoc
class _$CategoryModelCopyWithImpl<$Res, $Val extends CategoryModel>
    implements $CategoryModelCopyWith<$Res> {
  _$CategoryModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CategoryModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? slug = freezed,
    Object? image = freezed,
    Object? count = null,
    Object? parentId = null,
    Object? childrenCount = null,
    Object? sortOrder = null,
    Object? backgroundColor = freezed,
    Object? circleBackgroundColor = freezed,
    Object? accentColor = freezed,
    Object? cardBackgroundColor = freezed,
    Object? textColor = freezed,
    Object? borderColor = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as int,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            slug: freezed == slug
                ? _value.slug
                : slug // ignore: cast_nullable_to_non_nullable
                      as String?,
            image: freezed == image
                ? _value.image
                : image // ignore: cast_nullable_to_non_nullable
                      as String?,
            count: null == count
                ? _value.count
                : count // ignore: cast_nullable_to_non_nullable
                      as int,
            parentId: null == parentId
                ? _value.parentId
                : parentId // ignore: cast_nullable_to_non_nullable
                      as int,
            childrenCount: null == childrenCount
                ? _value.childrenCount
                : childrenCount // ignore: cast_nullable_to_non_nullable
                      as int,
            sortOrder: null == sortOrder
                ? _value.sortOrder
                : sortOrder // ignore: cast_nullable_to_non_nullable
                      as int,
            backgroundColor: freezed == backgroundColor
                ? _value.backgroundColor
                : backgroundColor // ignore: cast_nullable_to_non_nullable
                      as String?,
            circleBackgroundColor: freezed == circleBackgroundColor
                ? _value.circleBackgroundColor
                : circleBackgroundColor // ignore: cast_nullable_to_non_nullable
                      as String?,
            accentColor: freezed == accentColor
                ? _value.accentColor
                : accentColor // ignore: cast_nullable_to_non_nullable
                      as String?,
            cardBackgroundColor: freezed == cardBackgroundColor
                ? _value.cardBackgroundColor
                : cardBackgroundColor // ignore: cast_nullable_to_non_nullable
                      as String?,
            textColor: freezed == textColor
                ? _value.textColor
                : textColor // ignore: cast_nullable_to_non_nullable
                      as String?,
            borderColor: freezed == borderColor
                ? _value.borderColor
                : borderColor // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CategoryModelImplCopyWith<$Res>
    implements $CategoryModelCopyWith<$Res> {
  factory _$$CategoryModelImplCopyWith(
    _$CategoryModelImpl value,
    $Res Function(_$CategoryModelImpl) then,
  ) = __$$CategoryModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int id,
    String name,
    String? slug,
    String? image,
    int count,
    int parentId,
    int childrenCount,
    int sortOrder,
    String? backgroundColor,
    String? circleBackgroundColor,
    String? accentColor,
    String? cardBackgroundColor,
    String? textColor,
    String? borderColor,
  });
}

/// @nodoc
class __$$CategoryModelImplCopyWithImpl<$Res>
    extends _$CategoryModelCopyWithImpl<$Res, _$CategoryModelImpl>
    implements _$$CategoryModelImplCopyWith<$Res> {
  __$$CategoryModelImplCopyWithImpl(
    _$CategoryModelImpl _value,
    $Res Function(_$CategoryModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CategoryModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? slug = freezed,
    Object? image = freezed,
    Object? count = null,
    Object? parentId = null,
    Object? childrenCount = null,
    Object? sortOrder = null,
    Object? backgroundColor = freezed,
    Object? circleBackgroundColor = freezed,
    Object? accentColor = freezed,
    Object? cardBackgroundColor = freezed,
    Object? textColor = freezed,
    Object? borderColor = freezed,
  }) {
    return _then(
      _$CategoryModelImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as int,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        slug: freezed == slug
            ? _value.slug
            : slug // ignore: cast_nullable_to_non_nullable
                  as String?,
        image: freezed == image
            ? _value.image
            : image // ignore: cast_nullable_to_non_nullable
                  as String?,
        count: null == count
            ? _value.count
            : count // ignore: cast_nullable_to_non_nullable
                  as int,
        parentId: null == parentId
            ? _value.parentId
            : parentId // ignore: cast_nullable_to_non_nullable
                  as int,
        childrenCount: null == childrenCount
            ? _value.childrenCount
            : childrenCount // ignore: cast_nullable_to_non_nullable
                  as int,
        sortOrder: null == sortOrder
            ? _value.sortOrder
            : sortOrder // ignore: cast_nullable_to_non_nullable
                  as int,
        backgroundColor: freezed == backgroundColor
            ? _value.backgroundColor
            : backgroundColor // ignore: cast_nullable_to_non_nullable
                  as String?,
        circleBackgroundColor: freezed == circleBackgroundColor
            ? _value.circleBackgroundColor
            : circleBackgroundColor // ignore: cast_nullable_to_non_nullable
                  as String?,
        accentColor: freezed == accentColor
            ? _value.accentColor
            : accentColor // ignore: cast_nullable_to_non_nullable
                  as String?,
        cardBackgroundColor: freezed == cardBackgroundColor
            ? _value.cardBackgroundColor
            : cardBackgroundColor // ignore: cast_nullable_to_non_nullable
                  as String?,
        textColor: freezed == textColor
            ? _value.textColor
            : textColor // ignore: cast_nullable_to_non_nullable
                  as String?,
        borderColor: freezed == borderColor
            ? _value.borderColor
            : borderColor // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$CategoryModelImpl implements _CategoryModel {
  const _$CategoryModelImpl({
    required this.id,
    required this.name,
    this.slug,
    this.image,
    this.count = 0,
    this.parentId = 0,
    this.childrenCount = 0,
    this.sortOrder = 0,
    this.backgroundColor,
    this.circleBackgroundColor,
    this.accentColor,
    this.cardBackgroundColor,
    this.textColor,
    this.borderColor,
  });

  @override
  final int id;
  @override
  final String name;
  @override
  final String? slug;

  /// Category image URL (optional).
  @override
  final String? image;

  /// Number of products in this category.
  @override
  @JsonKey()
  final int count;

  /// Parent category term id (0 means main category).
  @override
  @JsonKey()
  final int parentId;

  /// Number of direct child categories if provided by API.
  @override
  @JsonKey()
  final int childrenCount;

  /// Custom sort order.
  @override
  @JsonKey()
  final int sortOrder;

  /// Custom background color for circle on home screen.
  @override
  final String? backgroundColor;

  /// Custom background color for inner circle (behind icon/image) on home screen.
  @override
  final String? circleBackgroundColor;

  /// Custom accent color for icon/text on home screen.
  @override
  final String? accentColor;

  /// Custom card background color.
  @override
  final String? cardBackgroundColor;

  /// Custom text color.
  @override
  final String? textColor;

  /// Custom card border color.
  @override
  final String? borderColor;

  @override
  String toString() {
    return 'CategoryModel(id: $id, name: $name, slug: $slug, image: $image, count: $count, parentId: $parentId, childrenCount: $childrenCount, sortOrder: $sortOrder, backgroundColor: $backgroundColor, circleBackgroundColor: $circleBackgroundColor, accentColor: $accentColor, cardBackgroundColor: $cardBackgroundColor, textColor: $textColor, borderColor: $borderColor)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CategoryModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.slug, slug) || other.slug == slug) &&
            (identical(other.image, image) || other.image == image) &&
            (identical(other.count, count) || other.count == count) &&
            (identical(other.parentId, parentId) ||
                other.parentId == parentId) &&
            (identical(other.childrenCount, childrenCount) ||
                other.childrenCount == childrenCount) &&
            (identical(other.sortOrder, sortOrder) ||
                other.sortOrder == sortOrder) &&
            (identical(other.backgroundColor, backgroundColor) ||
                other.backgroundColor == backgroundColor) &&
            (identical(other.circleBackgroundColor, circleBackgroundColor) ||
                other.circleBackgroundColor == circleBackgroundColor) &&
            (identical(other.accentColor, accentColor) ||
                other.accentColor == accentColor) &&
            (identical(other.cardBackgroundColor, cardBackgroundColor) ||
                other.cardBackgroundColor == cardBackgroundColor) &&
            (identical(other.textColor, textColor) ||
                other.textColor == textColor) &&
            (identical(other.borderColor, borderColor) ||
                other.borderColor == borderColor));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    name,
    slug,
    image,
    count,
    parentId,
    childrenCount,
    sortOrder,
    backgroundColor,
    circleBackgroundColor,
    accentColor,
    cardBackgroundColor,
    textColor,
    borderColor,
  );

  /// Create a copy of CategoryModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CategoryModelImplCopyWith<_$CategoryModelImpl> get copyWith =>
      __$$CategoryModelImplCopyWithImpl<_$CategoryModelImpl>(this, _$identity);
}

abstract class _CategoryModel implements CategoryModel {
  const factory _CategoryModel({
    required final int id,
    required final String name,
    final String? slug,
    final String? image,
    final int count,
    final int parentId,
    final int childrenCount,
    final int sortOrder,
    final String? backgroundColor,
    final String? circleBackgroundColor,
    final String? accentColor,
    final String? cardBackgroundColor,
    final String? textColor,
    final String? borderColor,
  }) = _$CategoryModelImpl;

  @override
  int get id;
  @override
  String get name;
  @override
  String? get slug;

  /// Category image URL (optional).
  @override
  String? get image;

  /// Number of products in this category.
  @override
  int get count;

  /// Parent category term id (0 means main category).
  @override
  int get parentId;

  /// Number of direct child categories if provided by API.
  @override
  int get childrenCount;

  /// Custom sort order.
  @override
  int get sortOrder;

  /// Custom background color for circle on home screen.
  @override
  String? get backgroundColor;

  /// Custom background color for inner circle (behind icon/image) on home screen.
  @override
  String? get circleBackgroundColor;

  /// Custom accent color for icon/text on home screen.
  @override
  String? get accentColor;

  /// Custom card background color.
  @override
  String? get cardBackgroundColor;

  /// Custom text color.
  @override
  String? get textColor;

  /// Custom card border color.
  @override
  String? get borderColor;

  /// Create a copy of CategoryModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CategoryModelImplCopyWith<_$CategoryModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

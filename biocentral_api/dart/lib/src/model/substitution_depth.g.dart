// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'substitution_depth.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const SubstitutionDepthMethodEnum _$substitutionDepthMethodEnum_poisson =
    const SubstitutionDepthMethodEnum._('poisson');

SubstitutionDepthMethodEnum _$substitutionDepthMethodEnumValueOf(String name) {
  switch (name) {
    case 'poisson':
      return _$substitutionDepthMethodEnum_poisson;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<SubstitutionDepthMethodEnum>
    _$substitutionDepthMethodEnumValues =
    BuiltSet<SubstitutionDepthMethodEnum>(const <SubstitutionDepthMethodEnum>[
  _$substitutionDepthMethodEnum_poisson,
]);

Serializer<SubstitutionDepthMethodEnum>
    _$substitutionDepthMethodEnumSerializer =
    _$SubstitutionDepthMethodEnumSerializer();

class _$SubstitutionDepthMethodEnumSerializer
    implements PrimitiveSerializer<SubstitutionDepthMethodEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'poisson': 'poisson',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'poisson': 'poisson',
  };

  @override
  final Iterable<Type> types = const <Type>[SubstitutionDepthMethodEnum];
  @override
  final String wireName = 'SubstitutionDepthMethodEnum';

  @override
  Object serialize(Serializers serializers, SubstitutionDepthMethodEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  SubstitutionDepthMethodEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      SubstitutionDepthMethodEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$SubstitutionDepth extends SubstitutionDepth {
  @override
  final OneOf oneOf;

  factory _$SubstitutionDepth(
          [void Function(SubstitutionDepthBuilder)? updates]) =>
      (SubstitutionDepthBuilder()..update(updates))._build();

  _$SubstitutionDepth._({required this.oneOf}) : super._();
  @override
  SubstitutionDepth rebuild(void Function(SubstitutionDepthBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SubstitutionDepthBuilder toBuilder() =>
      SubstitutionDepthBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SubstitutionDepth && oneOf == other.oneOf;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, oneOf.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SubstitutionDepth')
          ..add('oneOf', oneOf))
        .toString();
  }
}

class SubstitutionDepthBuilder
    implements Builder<SubstitutionDepth, SubstitutionDepthBuilder> {
  _$SubstitutionDepth? _$v;

  OneOf? _oneOf;
  OneOf? get oneOf => _$this._oneOf;
  set oneOf(OneOf? oneOf) => _$this._oneOf = oneOf;

  SubstitutionDepthBuilder() {
    SubstitutionDepth._defaults(this);
  }

  SubstitutionDepthBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _oneOf = $v.oneOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SubstitutionDepth other) {
    _$v = other as _$SubstitutionDepth;
  }

  @override
  void update(void Function(SubstitutionDepthBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SubstitutionDepth build() => _build();

  _$SubstitutionDepth _build() {
    final _$result = _$v ??
        _$SubstitutionDepth._(
          oneOf: BuiltValueNullFieldError.checkNotNull(
              oneOf, r'SubstitutionDepth', 'oneOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

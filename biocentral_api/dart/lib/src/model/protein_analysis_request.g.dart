// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'protein_analysis_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProteinAnalysisRequest extends ProteinAnalysisRequest {
  @override
  final BuiltMap<String, String> sequenceData;
  @override
  final String? plmName;

  factory _$ProteinAnalysisRequest(
          [void Function(ProteinAnalysisRequestBuilder)? updates]) =>
      (ProteinAnalysisRequestBuilder()..update(updates))._build();

  _$ProteinAnalysisRequest._({required this.sequenceData, this.plmName})
      : super._();
  @override
  ProteinAnalysisRequest rebuild(
          void Function(ProteinAnalysisRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProteinAnalysisRequestBuilder toBuilder() =>
      ProteinAnalysisRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProteinAnalysisRequest &&
        sequenceData == other.sequenceData &&
        plmName == other.plmName;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, sequenceData.hashCode);
    _$hash = $jc(_$hash, plmName.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProteinAnalysisRequest')
          ..add('sequenceData', sequenceData)
          ..add('plmName', plmName))
        .toString();
  }
}

class ProteinAnalysisRequestBuilder
    implements Builder<ProteinAnalysisRequest, ProteinAnalysisRequestBuilder> {
  _$ProteinAnalysisRequest? _$v;

  MapBuilder<String, String>? _sequenceData;
  MapBuilder<String, String> get sequenceData =>
      _$this._sequenceData ??= MapBuilder<String, String>();
  set sequenceData(MapBuilder<String, String>? sequenceData) =>
      _$this._sequenceData = sequenceData;

  String? _plmName;
  String? get plmName => _$this._plmName;
  set plmName(String? plmName) => _$this._plmName = plmName;

  ProteinAnalysisRequestBuilder() {
    ProteinAnalysisRequest._defaults(this);
  }

  ProteinAnalysisRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _sequenceData = $v.sequenceData.toBuilder();
      _plmName = $v.plmName;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProteinAnalysisRequest other) {
    _$v = other as _$ProteinAnalysisRequest;
  }

  @override
  void update(void Function(ProteinAnalysisRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProteinAnalysisRequest build() => _build();

  _$ProteinAnalysisRequest _build() {
    _$ProteinAnalysisRequest _$result;
    try {
      _$result = _$v ??
          _$ProteinAnalysisRequest._(
            sequenceData: sequenceData.build(),
            plmName: plmName,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'sequenceData';
        sequenceData.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ProteinAnalysisRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

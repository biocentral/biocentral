// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'uni_prot_comment.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$UniProtComment extends UniProtComment {
  @override
  final String topic;
  @override
  final String text;

  factory _$UniProtComment([void Function(UniProtCommentBuilder)? updates]) =>
      (UniProtCommentBuilder()..update(updates))._build();

  _$UniProtComment._({required this.topic, required this.text}) : super._();
  @override
  UniProtComment rebuild(void Function(UniProtCommentBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  UniProtCommentBuilder toBuilder() => UniProtCommentBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is UniProtComment &&
        topic == other.topic &&
        text == other.text;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, topic.hashCode);
    _$hash = $jc(_$hash, text.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'UniProtComment')
          ..add('topic', topic)
          ..add('text', text))
        .toString();
  }
}

class UniProtCommentBuilder
    implements Builder<UniProtComment, UniProtCommentBuilder> {
  _$UniProtComment? _$v;

  String? _topic;
  String? get topic => _$this._topic;
  set topic(String? topic) => _$this._topic = topic;

  String? _text;
  String? get text => _$this._text;
  set text(String? text) => _$this._text = text;

  UniProtCommentBuilder() {
    UniProtComment._defaults(this);
  }

  UniProtCommentBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _topic = $v.topic;
      _text = $v.text;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(UniProtComment other) {
    _$v = other as _$UniProtComment;
  }

  @override
  void update(void Function(UniProtCommentBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  UniProtComment build() => _build();

  _$UniProtComment _build() {
    final _$result = _$v ??
        _$UniProtComment._(
          topic: BuiltValueNullFieldError.checkNotNull(
              topic, r'UniProtComment', 'topic'),
          text: BuiltValueNullFieldError.checkNotNull(
              text, r'UniProtComment', 'text'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint

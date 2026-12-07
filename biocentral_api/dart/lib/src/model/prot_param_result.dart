//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:biocentral_api/src/model/half_life.dart';
import 'package:built_collection/built_collection.dart';
import 'package:biocentral_api/src/model/extinction_coefficient.dart';
import 'package:biocentral_api/src/model/residue_composition.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'prot_param_result.g.dart';

/// Physico-chemical parameters in the style of Expasy ProtParam (computed with Biopython).  Ambiguous or non-standard residues (X, B, Z, U, O, J, ...) are skipped for all parameters except length and composition, where they are reported like in ProtParam.
///
/// Properties:
/// * [length] - Number of amino acids (including ambiguous residues)
/// * [nAnalyzed] - Number of unambiguous residues used for the parameters below
/// * [composition] - One-letter code -> count and percentage, including U, O, B, Z and X (all other characters are reported as X)
/// * [molecularWeight] - Molecular weight in Da
/// * [theoreticalPi] - Theoretical isoelectric point
/// * [nNegative] - Total number of negatively charged residues (Asp + Glu)
/// * [nPositive] - Total number of positively charged residues (Arg + Lys)
/// * [atomicComposition] - Element -> number of atoms
/// * [formula] - Chemical formula
/// * [nAtoms] - Total number of atoms
/// * [extinctionCystines] - Assuming all pairs of Cys residues form cystines
/// * [extinctionReduced] - Assuming all Cys residues are reduced
/// * [nTerminalResidue] - N-terminal residue of the sequence
/// * [halfLifeMammalian] - Mammalian reticulocytes, in vitro
/// * [halfLifeYeast] - Yeast, in vivo
/// * [halfLifeEColi] - Escherichia coli, in vivo
/// * [instabilityIndex] - Instability index (II)
/// * [isStable] - Protein is classified as stable (II < 40)
/// * [aliphaticIndex] - Aliphatic index
/// * [gravy] - Grand average of hydropathicity (GRAVY)
@BuiltValue()
abstract class ProtParamResult implements Built<ProtParamResult, ProtParamResultBuilder> {
  /// Number of amino acids (including ambiguous residues)
  @BuiltValueField(wireName: r'length')
  int get length;

  /// Number of unambiguous residues used for the parameters below
  @BuiltValueField(wireName: r'n_analyzed')
  int get nAnalyzed;

  /// One-letter code -> count and percentage, including U, O, B, Z and X (all other characters are reported as X)
  @BuiltValueField(wireName: r'composition')
  BuiltMap<String, ResidueComposition> get composition;

  /// Molecular weight in Da
  @BuiltValueField(wireName: r'molecular_weight')
  num get molecularWeight;

  /// Theoretical isoelectric point
  @BuiltValueField(wireName: r'theoretical_pi')
  num get theoreticalPi;

  /// Total number of negatively charged residues (Asp + Glu)
  @BuiltValueField(wireName: r'n_negative')
  int get nNegative;

  /// Total number of positively charged residues (Arg + Lys)
  @BuiltValueField(wireName: r'n_positive')
  int get nPositive;

  /// Element -> number of atoms
  @BuiltValueField(wireName: r'atomic_composition')
  BuiltMap<String, int> get atomicComposition;

  /// Chemical formula
  @BuiltValueField(wireName: r'formula')
  String get formula;

  /// Total number of atoms
  @BuiltValueField(wireName: r'n_atoms')
  int get nAtoms;

  /// Assuming all pairs of Cys residues form cystines
  @BuiltValueField(wireName: r'extinction_cystines')
  ExtinctionCoefficient get extinctionCystines;

  /// Assuming all Cys residues are reduced
  @BuiltValueField(wireName: r'extinction_reduced')
  ExtinctionCoefficient get extinctionReduced;

  /// N-terminal residue of the sequence
  @BuiltValueField(wireName: r'n_terminal_residue')
  String get nTerminalResidue;

  /// Mammalian reticulocytes, in vitro
  @BuiltValueField(wireName: r'half_life_mammalian')
  HalfLife get halfLifeMammalian;

  /// Yeast, in vivo
  @BuiltValueField(wireName: r'half_life_yeast')
  HalfLife get halfLifeYeast;

  /// Escherichia coli, in vivo
  @BuiltValueField(wireName: r'half_life_e_coli')
  HalfLife get halfLifeEColi;

  /// Instability index (II)
  @BuiltValueField(wireName: r'instability_index')
  num get instabilityIndex;

  /// Protein is classified as stable (II < 40)
  @BuiltValueField(wireName: r'is_stable')
  bool get isStable;

  /// Aliphatic index
  @BuiltValueField(wireName: r'aliphatic_index')
  num get aliphaticIndex;

  /// Grand average of hydropathicity (GRAVY)
  @BuiltValueField(wireName: r'gravy')
  num get gravy;

  ProtParamResult._();

  factory ProtParamResult([void updates(ProtParamResultBuilder b)]) = _$ProtParamResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProtParamResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProtParamResult> get serializer => _$ProtParamResultSerializer();
}

class _$ProtParamResultSerializer implements PrimitiveSerializer<ProtParamResult> {
  @override
  final Iterable<Type> types = const [ProtParamResult, _$ProtParamResult];

  @override
  final String wireName = r'ProtParamResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProtParamResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'length';
    yield serializers.serialize(
      object.length,
      specifiedType: const FullType(int),
    );
    yield r'n_analyzed';
    yield serializers.serialize(
      object.nAnalyzed,
      specifiedType: const FullType(int),
    );
    yield r'composition';
    yield serializers.serialize(
      object.composition,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType(ResidueComposition)]),
    );
    yield r'molecular_weight';
    yield serializers.serialize(
      object.molecularWeight,
      specifiedType: const FullType(num),
    );
    yield r'theoretical_pi';
    yield serializers.serialize(
      object.theoreticalPi,
      specifiedType: const FullType(num),
    );
    yield r'n_negative';
    yield serializers.serialize(
      object.nNegative,
      specifiedType: const FullType(int),
    );
    yield r'n_positive';
    yield serializers.serialize(
      object.nPositive,
      specifiedType: const FullType(int),
    );
    yield r'atomic_composition';
    yield serializers.serialize(
      object.atomicComposition,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType(int)]),
    );
    yield r'formula';
    yield serializers.serialize(
      object.formula,
      specifiedType: const FullType(String),
    );
    yield r'n_atoms';
    yield serializers.serialize(
      object.nAtoms,
      specifiedType: const FullType(int),
    );
    yield r'extinction_cystines';
    yield serializers.serialize(
      object.extinctionCystines,
      specifiedType: const FullType(ExtinctionCoefficient),
    );
    yield r'extinction_reduced';
    yield serializers.serialize(
      object.extinctionReduced,
      specifiedType: const FullType(ExtinctionCoefficient),
    );
    yield r'n_terminal_residue';
    yield serializers.serialize(
      object.nTerminalResidue,
      specifiedType: const FullType(String),
    );
    yield r'half_life_mammalian';
    yield serializers.serialize(
      object.halfLifeMammalian,
      specifiedType: const FullType(HalfLife),
    );
    yield r'half_life_yeast';
    yield serializers.serialize(
      object.halfLifeYeast,
      specifiedType: const FullType(HalfLife),
    );
    yield r'half_life_e_coli';
    yield serializers.serialize(
      object.halfLifeEColi,
      specifiedType: const FullType(HalfLife),
    );
    yield r'instability_index';
    yield serializers.serialize(
      object.instabilityIndex,
      specifiedType: const FullType(num),
    );
    yield r'is_stable';
    yield serializers.serialize(
      object.isStable,
      specifiedType: const FullType(bool),
    );
    yield r'aliphatic_index';
    yield serializers.serialize(
      object.aliphaticIndex,
      specifiedType: const FullType(num),
    );
    yield r'gravy';
    yield serializers.serialize(
      object.gravy,
      specifiedType: const FullType(num),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProtParamResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProtParamResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'length':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.length = valueDes;
          break;
        case r'n_analyzed':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.nAnalyzed = valueDes;
          break;
        case r'composition':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType(ResidueComposition)]),
          ) as BuiltMap<String, ResidueComposition>;
          result.composition.replace(valueDes);
          break;
        case r'molecular_weight':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.molecularWeight = valueDes;
          break;
        case r'theoretical_pi':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.theoreticalPi = valueDes;
          break;
        case r'n_negative':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.nNegative = valueDes;
          break;
        case r'n_positive':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.nPositive = valueDes;
          break;
        case r'atomic_composition':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType(int)]),
          ) as BuiltMap<String, int>;
          result.atomicComposition.replace(valueDes);
          break;
        case r'formula':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.formula = valueDes;
          break;
        case r'n_atoms':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.nAtoms = valueDes;
          break;
        case r'extinction_cystines':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ExtinctionCoefficient),
          ) as ExtinctionCoefficient;
          result.extinctionCystines.replace(valueDes);
          break;
        case r'extinction_reduced':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ExtinctionCoefficient),
          ) as ExtinctionCoefficient;
          result.extinctionReduced.replace(valueDes);
          break;
        case r'n_terminal_residue':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.nTerminalResidue = valueDes;
          break;
        case r'half_life_mammalian':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(HalfLife),
          ) as HalfLife;
          result.halfLifeMammalian.replace(valueDes);
          break;
        case r'half_life_yeast':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(HalfLife),
          ) as HalfLife;
          result.halfLifeYeast.replace(valueDes);
          break;
        case r'half_life_e_coli':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(HalfLife),
          ) as HalfLife;
          result.halfLifeEColi.replace(valueDes);
          break;
        case r'instability_index':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.instabilityIndex = valueDes;
          break;
        case r'is_stable':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isStable = valueDes;
          break;
        case r'aliphatic_index':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.aliphaticIndex = valueDes;
          break;
        case r'gravy':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.gravy = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProtParamResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProtParamResultBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


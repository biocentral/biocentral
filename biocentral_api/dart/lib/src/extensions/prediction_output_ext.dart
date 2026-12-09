import '../model/model_output_meta_data.dart';
import '../model/mutation_output.dart';
import '../model/per_residue_class_output.dart';
import '../model/per_residue_value_output.dart';
import '../model/per_sequence_class_output.dart';
import '../model/per_sequence_value_output.dart';
import '../model/prediction_output.dart';

extension PredictionOutputExt on PredictionOutput {
  /// The concrete output (PerResidueClassOutput, PerResidueValueOutput, PerSequenceClassOutput,
  /// PerSequenceValueOutput or MutationOutput)
  Object get concrete => oneOf.value!;

  /// Metadata of the output
  ModelOutputMetaData get metadata {
    final c = concrete;
    if (c is PerResidueClassOutput) return c.output;
    if (c is PerResidueValueOutput) return c.output;
    if (c is PerSequenceClassOutput) return c.output;
    if (c is PerSequenceValueOutput) return c.output;
    if (c is MutationOutput) return c.output;
    throw StateError('Unknown prediction output type: ${c.runtimeType}');
  }

  /// Name of the output, e.g. "d3_Yhat"
  String get outputName => metadata.name;

  /// Raw values of the output: String, List of num, num or List of MutationScore
  Object get rawValues {
    final c = concrete;
    if (c is PerResidueClassOutput) return c.values;
    if (c is PerResidueValueOutput) return c.values.toList();
    if (c is PerSequenceClassOutput) return c.values;
    if (c is PerSequenceValueOutput) return c.values;
    if (c is MutationOutput) return c.values.toList();
    throw StateError('Unknown prediction output type: ${c.runtimeType}');
  }

  /// String representation of the values, e.g. for storing in a database column.
  /// Per-residue values are comma separated.
  String get valueAsString {
    final v = rawValues;
    if (v is List) return v.join(',');
    return v.toString();
  }
}

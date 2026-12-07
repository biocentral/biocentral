import 'package:biocentral_api/src/model/task_dto_predictions_value_inner.dart';

/// Typed output of a prediction model for a single sequence.
///
/// Wraps one of `PerResidueClassOutput`, `PerResidueValueOutput`, `PerSequenceClassOutput`,
/// `PerSequenceValueOutput` or `MutationOutput`. Use `output.oneOf.value` to access the concrete output.
typedef PredictionOutput = TaskDTOPredictionsValueInner;

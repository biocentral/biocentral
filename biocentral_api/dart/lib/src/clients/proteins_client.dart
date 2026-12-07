import 'package:biocentral_api/src/api.dart' as gen;
import 'package:biocentral_api/src/model/clustering_request.dart';
import 'package:biocentral_api/src/model/perplexity_request.dart';
import 'package:biocentral_api/src/model/perplexity_result.dart';
import 'package:biocentral_api/src/model/protein_analysis_request.dart';
import 'package:biocentral_api/src/model/protein_analysis_result.dart';
import 'package:biocentral_api/src/model/task_dto.dart';
import 'package:biocentral_api/src/model/task_status.dart';
import 'package:biocentral_api/src/model/taxonomy_item.dart';
import 'package:biocentral_api/src/model/taxonomy_request.dart';
import 'package:built_collection/built_collection.dart';

import 'tasks/biocentral_server_task.dart';
import 'tasks/dto_handler.dart';
import 'tasks/submit_task.dart';

class _ClusterDtoHandler extends DtoHandler<Map<String, List<String>>> {
  @override
  Map<String, List<String>>? handle(List<TaskDTO> dtos) {
    for (final dto in dtos) {
      if (dto.status == TaskStatus.FINISHED) {
        return dto.clusteredData?.asMap().map((k, v) => MapEntry(k, v.toList()));
      }
    }
    return null;
  }
}

class _PerplexityDtoHandler extends DtoHandler<PerplexityResult> {
  @override
  PerplexityResult? handle(List<TaskDTO> dtos) {
    for (final dto in dtos) {
      if (dto.status == TaskStatus.FINISHED) {
        return dto.perplexityResult;
      }
    }
    return null;
  }
}

class _ProteinAnalysisDtoHandler extends DtoHandler<List<ProteinAnalysisResult>> {
  @override
  List<ProteinAnalysisResult>? handle(List<TaskDTO> dtos) {
    for (final dto in dtos) {
      if (dto.status == TaskStatus.FINISHED) {
        return dto.proteinAnalysisResults?.toList();
      }
    }
    return null;
  }
}

class ProteinsClient {
  /// Retrieve taxonomy data for the provided taxonomy IDs.
  Future<BuiltList<TaxonomyItem>?> taxonomy({
    required gen.BiocentralApi api,
    required List<int> taxonomyIds,
  }) async {
    final proteinsApi = api.getProteinsApi();
    final req = TaxonomyRequest((b) => b..taxonomyIds.replace(BuiltList<int>(taxonomyIds)));

    try {
      final resp = await proteinsApi.taxonomyApiV1ProteinServiceTaxonomyPost(taxonomyRequest: req);
      return resp.data?.taxonomy;
    } catch (e) {
      print('Exception when calling ProteinsApi->taxonomy: $e');
      return null;
    }
  }

  Future<BiocentralServerTask<Map<String, List<String>>>> cluster({
    required gen.BiocentralApi api,
    required Map<String, String> sequenceData,
    required double sequenceIdentityThreshold,
  }) async {
    assert(sequenceData.isNotEmpty, 'No sequences provided');
    final seqValues = sequenceData.values.toList();
    assert(seqValues.length == seqValues.toSet().length, 'Duplicate sequences provided');

    final proteinsApi = api.getProteinsApi();
    final clusteringRequest = ClusteringRequest((b) => b
      ..sequenceData.replace(BuiltMap<String, String>(sequenceData))
      ..sequenceIdentityThreshold = sequenceIdentityThreshold);

    final taskId = await submitTask(
      () => proteinsApi.triggerProteinClusteringApiV1ProteinServiceClusterPost(clusteringRequest: clusteringRequest),
    );

    return BiocentralServerTask<Map<String, List<String>>>(
      taskId: taskId,
      api: api,
      dtoHandler: _ClusterDtoHandler(),
    );
  }

  Future<BiocentralServerTask<PerplexityResult>> perplexity({
    required gen.BiocentralApi api,
    required Map<String, String> sequenceData,
    required String plmName,
  }) async {
    assert(sequenceData.isNotEmpty, 'No sequences provided');
    final seqValues = sequenceData.values.toList();
    assert(seqValues.length == seqValues.toSet().length, 'Duplicate sequences provided');

    final proteinsApi = api.getProteinsApi();
    final perplexityRequest = PerplexityRequest((b) => b
      ..sequenceData.replace(BuiltMap<String, String>(sequenceData))
      ..plmName = plmName);

    final taskId = await submitTask(
      () => proteinsApi.triggerProteinPerplexityApiV1ProteinServicePerplexityPost(perplexityRequest: perplexityRequest),
    );

    return BiocentralServerTask<PerplexityResult>(
      taskId: taskId,
      api: api,
      dtoHandler: _PerplexityDtoHandler(),
    );
  }

  /// Run the unified protein analysis (all prediction models, perplexity and ProtParam parameters).
  ///
  /// Returns one [ProteinAnalysisResult] per sequence. If [plmName] is null, the server default (ESM-2 650M)
  /// is used for the perplexity calculation.
  Future<BiocentralServerTask<List<ProteinAnalysisResult>>> analyze({
    required gen.BiocentralApi api,
    required Map<String, String> sequenceData,
    String? plmName,
  }) async {
    assert(sequenceData.isNotEmpty, 'No sequences provided');
    final seqValues = sequenceData.values.toList();
    assert(seqValues.length == seqValues.toSet().length, 'Duplicate sequences provided');

    final proteinsApi = api.getProteinsApi();
    final analysisRequest = ProteinAnalysisRequest((b) {
      b.sequenceData.replace(BuiltMap<String, String>(sequenceData));
      if (plmName != null) {
        b.plmName = plmName;
      }
    });

    final taskId = await submitTask(
      () => proteinsApi.triggerProteinAnalysisApiV1ProteinServiceAnalyzePost(proteinAnalysisRequest: analysisRequest),
    );

    return BiocentralServerTask<List<ProteinAnalysisResult>>(
      taskId: taskId,
      api: api,
      dtoHandler: _ProteinAnalysisDtoHandler(),
    );
  }
}

import 'dart:convert';

import 'package:biocentral/sdk/model/biocentral_protein.dart';
import 'package:bio_flutter/bio_flutter.dart';
import 'package:biocentral/plugins/proteins/domain/protein_repository.dart';
import 'package:biocentral/sdk/biocentral_sdk.dart';
import 'package:biocentral_api/biocentral_api.dart';
import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

final class LoadProteinsFromFileCommand extends BiocentralCommand<BiocentralDatabaseUpdate<Protein>> {
  final BiocentralProjectRepository _biocentralProjectRepository;
  final ProteinRepository _proteinRepository;

  final XFile? _xFile;
  final BiocentralAssetDataset? _assetDataset;
  final DatabaseImportMode _importMode;

  LoadProteinsFromFileCommand({
    required this._biocentralProjectRepository,
    required this._proteinRepository,
    required this._xFile,
    required this._assetDataset,
    required this._importMode,
  });

  String _getFileContentFromAssetDataset(ByteData dataset) {
    final buffer = dataset.buffer;
    final Uint8List bytes = buffer.asUint8List(dataset.offsetInBytes, dataset.lengthInBytes);
    return String.fromCharCodes(bytes);
  }

  Future<LoadedFileData?> _handleAssetDatasetLoad() async {
    if (_assetDataset != null) {
      final ByteData dataset = await rootBundle.load(_assetDataset.path);

      final String fileContent = _getFileContentFromAssetDataset(dataset);

      final fileData = LoadedFileData(content: fileContent, name: '', extension: '');
      return fileData;
    }
    return null;
  }

  @override
  Stream<BiocentralCommandLog<BiocentralDatabaseUpdate<Protein>>> execute() async* {
    BiocentralCommandLog<BiocentralDatabaseUpdate<Protein>> log = initLog();
    yield log = log.logInfo(information: 'Loading proteins from file..');

    if (_xFile == null && _assetDataset == null) {
      yield log.errored(error: 'Did not receive any data to load!');
      return;
    }

    // TODO Change handleLoad to return Either
    final LoadedFileData? fileData = (await _handleAssetDatasetLoad()) ??
        (await _biocentralProjectRepository.handleLoad(xFile: _xFile)).getOrElse((l) => null);
    if (fileData == null) {
      yield log.errored(error: 'Could not retrieve file data!');
      return;
    }
    final update = await _proteinRepository.importEntitiesFromFile(fileData, _importMode);

    yield log.finish(
      result: BiocentralCommandResult(update, update.serialize()),
      finalProgress: BiocentralCommandProgress(
        information: 'Finished loading proteins from file!',
        current: update.result.length,
        total: update.result.length,
      ),
    );
  }

  @override
  void acceptResult(BiocentralCommandLog? resultLog) {
    final commandResult = resultLog?.result?.result;
    if (commandResult != null && commandResult is BiocentralDatabaseUpdate) {
      _proteinRepository.acceptDatabaseUpdate(commandResult as BiocentralDatabaseUpdate<Protein>);
    }
  }

  @override
  Map<String, dynamic> getConfigMap() {
    return {
      'fileName': _assetDataset?.name ?? _xFile?.name,
      'fileExtension': _assetDataset?.path ?? _xFile?.extension,
      'importMode': _importMode.name,
    };
  }

  @override
  String get typeName => 'LoadProteinsFromFileCommand';
}

final class ExportProteinsCommand extends BiocentralCommand<String> {
  final BiocentralProjectRepository _biocentralProjectRepository;
  final ProteinRepository _proteinRepository;

  final String? _filePath;

  ExportProteinsCommand(
      {required this._biocentralProjectRepository,
      required this._proteinRepository,
      required String this._filePath});

  @override
  Stream<BiocentralCommandLog<String>> execute() async* {
    BiocentralCommandLog<String> log = initLog();
    yield log = log.logInfo(information: 'Exporting proteins..');

    final saveEither = await _biocentralProjectRepository.handleExternalSave(
      fileName: 'proteins.fasta',
      contentFunction: () async => _proteinRepository.convertToString('fasta'),
      dirPath: _filePath, // TODO THIS WILL NOT WORK CORRECTLY IF A FILE WAS CHOSEN
    );
    yield saveEither.match(
      (l) => log.errored(error: l.message),
      (r) => log.finish(
        result: BiocentralCommandResult(r!, {'filePath': r}),
        finalProgress: BiocentralCommandProgress(
          information: 'Finished exporting proteins!',
          current: _proteinRepository.databaseToList().length,
          total: _proteinRepository.databaseToList().length,
        ),
      ),
    );
  }

  @override
  void acceptResult(BiocentralCommandLog? resultLog) {
    // Nothing to do
  }

  @override
  Map<String, dynamic> getConfigMap() {
    return {
      'filePath': _filePath,
    };
  }

  @override
  String get typeName => 'ExportProteinsCommand';
}

final class LoadCustomAttributesFromFileCommand extends BiocentralCommand<BiocentralDatabaseUpdate<Protein>> {
  final BiocentralProjectRepository _biocentralProjectRepository;
  final ProteinRepository _proteinRepository;

  final XFile? _xFile;
  final LoadedFileData? _fileData;
  final DatabaseImportMode _importMode;

  LoadCustomAttributesFromFileCommand({
    required this._biocentralProjectRepository,
    required this._proteinRepository,
    required this._xFile,
    required this._fileData,
    required this._importMode,
  });

  @override
  Stream<BiocentralCommandLog<BiocentralDatabaseUpdate<Protein>>> execute() async* {
    BiocentralCommandLog<BiocentralDatabaseUpdate<Protein>> log = initLog();
    yield log = log.logInfo(information: 'Loading attributes from file..');

    if (_xFile == null && _fileData == null) {
      yield log.errored(error: 'Did not receive any data to load!');
      return;
    }
    // TODO Change handleLoad to return Either
    final LoadedFileData? fileData =
        _fileData ?? (await _biocentralProjectRepository.handleLoad(xFile: _xFile)).getOrElse((l) => null);
    if (fileData == null) {
      yield log.errored(error: 'Could not retrieve file data!');
      return;
    }
    final update = await _proteinRepository.importCustomAttributesFromFile(fileData);
    yield log.finish(
      result: BiocentralCommandResult(update, update.serialize()),
      finalProgress: BiocentralCommandProgress(
        information: 'Finished loading attributes from file!',
        current: update.result.length,
        total: update.result.length,
      ),
    );
  }

  @override
  void acceptResult(BiocentralCommandLog? resultLog) {
    final commandResult = resultLog?.result?.result;
    if (commandResult != null && commandResult is BiocentralDatabaseUpdate) {
      _proteinRepository.acceptDatabaseUpdate(commandResult as BiocentralDatabaseUpdate<Protein>);
    }
  }

  @override
  Map<String, dynamic> getConfigMap() {
    return {
      'fileName': _fileData?.name ?? _xFile?.name,
      'fileExtension': _fileData?.extension ?? _xFile?.extension,
      'importMode': _importMode.name,
    };
  }

  @override
  String get typeName => 'LoadCustomAttributesFromFileCommand';
}

final class RetrieveTaxonomyCommand extends BiocentralCommand<BiocentralDatabaseUpdate<Protein>> {
  final BiocentralProjectRepository _biocentralProjectRepository;
  final BiocentralAPIRepository _apiRepository;
  final ProteinRepository _proteinRepository;

  // TODO Use import mode
  final DatabaseImportMode _importMode;

  RetrieveTaxonomyCommand({
    required this._biocentralProjectRepository,
    required this._apiRepository,
    required this._proteinRepository,
    required this._importMode,
  });

  static int checkNumberOfIDsAvailable(Map<String, Protein> proteinMap) {
    final Set<int> taxonomyIDs = ProteinRepository.getTaxonomyIDs(proteinMap);
    return taxonomyIDs.length;
  }

  @override
  Stream<BiocentralCommandLog<BiocentralDatabaseUpdate<Protein>>> execute() async* {
    BiocentralCommandLog<BiocentralDatabaseUpdate<Protein>> log = initLog();
    yield log = log.logInfo(information: 'Retrieving taxonomy information..');

    final Set<int> taxonomyIDs = ProteinRepository.getTaxonomyIDs(_proteinRepository.databaseToMap());

    if (taxonomyIDs.isEmpty) {
      yield log.errored(error: 'No taxonomy data available!');
      return;
    }
    final biocentralAPI = _apiRepository.getBiocentralAPI();
    final taxonomyItems = await biocentralAPI.taxonomy(taxonomyIds: taxonomyIDs.toList());
    if (taxonomyItems == null) {
      yield log.errored(error: 'Taxonomy data could not be retrieved!');
      return;
    }
    final taxonomyData = Map.fromEntries(
      taxonomyItems.map(
        (item) => MapEntry(item.taxonomyId, Taxonomy(id: item.taxonomyId, name: item.name, family: item.family)),
      ),
    );
    final update = await _proteinRepository.addTaxonomyData(taxonomyData);

    yield log.finish(
      result: BiocentralCommandResult(update, update.serialize()),
      finalProgress: BiocentralCommandProgress(
        information: 'Finished retrieving taxonomy information!',
        current: taxonomyData.keys.length,
        total: taxonomyData.keys.length,
      ),
    );
  }

  @override
  void acceptResult(BiocentralCommandLog? resultLog) {
    final commandResult = resultLog?.result?.result;
    if (commandResult != null && commandResult is BiocentralDatabaseUpdate) {
      _proteinRepository.acceptDatabaseUpdate(commandResult as BiocentralDatabaseUpdate<Protein>);
    }
  }

  @override
  Map<String, dynamic> getConfigMap() {
    return {'importMode': _importMode.name};
  }

  @override
  String get typeName => 'RetrieveTaxonomyCommand';
}

final class ProteinPredictCommand extends BiocentralCommand<BiocentralDatabaseUpdate<Protein>> {
  final BiocentralProjectRepository _biocentralProjectRepository;
  final BiocentralAPIRepository _apiRepository;
  final ProteinRepository _proteinRepository;

  final Set<String> _selectedModels;

  // TODO Use import mode
  final DatabaseImportMode _importMode;

  ProteinPredictCommand({
    required this._biocentralProjectRepository,
    required this._apiRepository,
    required this._proteinRepository,
    required this._selectedModels,
    required this._importMode,
  });

  @override
  Stream<BiocentralCommandLog<BiocentralDatabaseUpdate<Protein>>> execute() async* {
    BiocentralCommandLog<BiocentralDatabaseUpdate<Protein>> log = initLog();
    yield log = log.logInfo(information: 'Predicting protein features..');

    final proteinMap = _proteinRepository.databaseToMap();
    final sequenceData = proteinMap.map((k, v) => MapEntry(k, v.sequence.seq));

    if (proteinMap.isEmpty) {
      yield log.errored(error: 'No protein data available!');
      return;
    }

    final biocentralAPI = _apiRepository.getBiocentralAPI();
    final biocentralTask =
        await biocentralAPI.predict(modelNames: _selectedModels.toList(), sequenceData: sequenceData);
    Map<String, List<PredictionOutput>> currentPredictions = {};
    await for (final (dto, predictions) in biocentralTask.run()) {
      if (predictions == null) {
        continue;
      }
      currentPredictions =
          Map.fromEntries(predictions.entries.map((entry) => MapEntry(entry.key, entry.value.toList())));
    }

    if (currentPredictions.isEmpty) {
      yield log.errored(error: 'Did not receive any predictions!');
      return;
    }
    final Map<String, Map<String, PredictionOutput>> predictionsByNames = {};
    for (final (entityID, predictions) in currentPredictions.entriesRecord) {
      for (final prediction in predictions) {
        final combinedName = '${prediction.outputName}-predicted';
        predictionsByNames.putIfAbsent(combinedName, () => {});
        predictionsByNames[combinedName]![entityID] = prediction;
      }
    }

    // Collect all predicted columns per protein, so that a single database update contains all of them
    final Map<String, Map<String, String>> attributesByEntity = {};
    for (final (combinedName, predictionMap) in predictionsByNames.entriesRecord) {
      for (final (entityID, prediction) in predictionMap.entriesRecord) {
        attributesByEntity.putIfAbsent(entityID, () => {})[combinedName] = prediction.valueAsString;
      }
    }
    final BiocentralDatabaseUpdate<Protein> update =
        await _proteinRepository.virtualize().updateEntitiesFromCustomAttributes(attributesByEntity);
    final int updatedCount = attributesByEntity.length;

    yield log.finish(
      result: BiocentralCommandResult(update, update.serialize()),
      finalProgress: BiocentralCommandProgress(
        information: 'Finished predicting protein properties!',
        current: updatedCount,
        total: updatedCount,
      ),
    );
  }

  @override
  void acceptResult(BiocentralCommandLog? resultLog) {
    final commandResult = resultLog?.result?.result;
    if (commandResult != null && commandResult is BiocentralDatabaseUpdate) {
      _proteinRepository.acceptDatabaseUpdate(commandResult as BiocentralDatabaseUpdate<Protein>);
    }
  }

  @override
  Map<String, dynamic> getConfigMap() {
    return {'selectedModels': _selectedModels.toList(), 'importMode': _importMode.name};
  }

  @override
  String get typeName => 'ProteinPredictCommand';
}

/// Runs the unified protein analysis on the server for one protein or the whole database.
final class ProteinAnalysisCommand extends BiocentralCommand<BiocentralDatabaseUpdate<BiocentralProtein>> {
  static const String defaultPlm = 'facebook/esm2_t33_650M_UR50D';

  final BiocentralAPIRepository _apiRepository;
  final ProteinRepository _proteinRepository;

  /// Null analyzes all proteins
  final String? _proteinId;
  final String _plmName;
  final DatabaseImportMode _importMode;

  ProteinAnalysisCommand({
    required this._apiRepository,
    required this._proteinRepository,
    required this._proteinId,
    this._plmName = defaultPlm,
    this._importMode = DatabaseImportMode.overwrite,
  });

  static BiocentralDatabaseUpdate<BiocentralProtein> buildBiocentralProteinDatabaseUpdate(Map<String, BiocentralProtein> proteinMap, List<ProteinAnalysisResult> results, DatabaseImportMode importMode) {
    final resultsById = {for (final r in results) r.seqId: r};
    final updateBuilder = BiocentralDatabaseUpdateBuilder<BiocentralProtein>(importMode);
    for (final entry in proteinMap.entries) {
      final protein = entry.value;
      final analysis = resultsById[entry.key];
      if (analysis != null) {
        updateBuilder.addResult(entry.key, protein.addAnalysisResult(analysis));
        updateBuilder.addUpdate(entry.key);
      } else {
        updateBuilder.addResult(entry.key, protein);
      }
    }
    final update = updateBuilder.collect();
    return update;
  }

  @override
  Stream<BiocentralCommandLog<BiocentralDatabaseUpdate<BiocentralProtein>>> execute() async* {
    BiocentralCommandLog<BiocentralDatabaseUpdate<BiocentralProtein>> log = initLog();
    yield log = log.logInfo(information: 'Analyzing proteins..');

    final proteinMap = _proteinRepository.databaseToMap();
    if (_proteinId != null && !proteinMap.containsKey(_proteinId)) {
      yield log.errored(error: 'Protein $_proteinId not found in database!');
      return;
    }
    final sequenceData = Map<String, String>.fromEntries(
      proteinMap.entries
          .where((e) => (_proteinId == null || e.key == _proteinId) && e.value.sequence.seq.isNotEmpty)
          .map((e) => MapEntry(e.key, e.value.sequence.seq)),
    );
    if (sequenceData.isEmpty) {
      yield log.errored(error: 'No protein sequences available!');
      return;
    }

    final biocentralAPI = _apiRepository.getBiocentralAPI();
    final biocentralTask = await biocentralAPI.analyzeProteins(sequenceData: sequenceData, plmName: _plmName);

    List<ProteinAnalysisResult> results = [];
    await for (final (dto, analysisResults) in biocentralTask.run()) {
      if (analysisResults != null) {
        results = analysisResults;
      }
    }

    if (results.isEmpty) {
      yield log.errored(error: 'Did not receive any analysis results!');
      return;
    }

    final update = buildBiocentralProteinDatabaseUpdate(proteinMap, results, _importMode);

    yield log.finish(
      result: BiocentralCommandResult(update, {'analyzedProteins': update.toUpdate.toList()}),
      finalProgress: BiocentralCommandProgress(
        information: 'Finished protein analysis!',
        current: results.length,
        total: sequenceData.length,
      ),
    );
  }

  @override
  void acceptResult(BiocentralCommandLog? resultLog) {
    final commandResult = resultLog?.result?.result;
    if (commandResult != null && commandResult is BiocentralDatabaseUpdate) {
      _proteinRepository.acceptDatabaseUpdate(commandResult as BiocentralDatabaseUpdate<BiocentralProtein>);
    }
  }

  @override
  Map<String, dynamic> getConfigMap() {
    return {'proteinId': _proteinId, 'plmName': _plmName, 'importMode': _importMode.name};
  }

  @override
  String get typeName => 'ProteinAnalysisCommand';
}

final class LoadProteinAnalysesFromFileCommand extends BiocentralCommand<BiocentralDatabaseUpdate<Protein>> {
  final BiocentralProjectRepository _biocentralProjectRepository;
  final ProteinRepository _proteinRepository;

  final XFile? _xFile;
  final DatabaseImportMode _importMode;

  LoadProteinAnalysesFromFileCommand({
    required this._biocentralProjectRepository,
    required this._proteinRepository,
    required this._xFile,
    required this._importMode,
  });

  @override
  Stream<BiocentralCommandLog<BiocentralDatabaseUpdate<Protein>>> execute() async* {
    BiocentralCommandLog<BiocentralDatabaseUpdate<Protein>> log = initLog();
    yield log = log.logInfo(information: 'Loading protein analyses from file..');

    if (_xFile == null) {
      yield log.errored(error: 'Did not receive any data to load!');
      return;
    }

    final LoadedFileData? fileData = (await _biocentralProjectRepository.handleLoad(xFile: _xFile)).getOrElse((l) => null);
    if (fileData == null) {
      yield log.errored(error: 'Could not retrieve file data!');
      return;
    }
    final decodedMap = jsonDecode(fileData.content) as Map<String, dynamic>;
    final List<ProteinAnalysisResult> analysisResults = [];
    for(final value in decodedMap.values) {
      final maybeDeserializedAnalysis = ProteinAnalysisResultSerial.deserialize(value);
      if(maybeDeserializedAnalysis != null) {
        analysisResults.add(maybeDeserializedAnalysis);
      }
    }

    final existingProteins = _proteinRepository.databaseToMap();
    final update = ProteinAnalysisCommand.buildBiocentralProteinDatabaseUpdate(existingProteins, analysisResults, _importMode);

    yield log.finish(
      result: BiocentralCommandResult(update, {'analyzedProteins': update.toUpdate.toList()}),
      finalProgress: BiocentralCommandProgress(
        information: 'Finished loading protein analyses!',
        current: analysisResults.length,
        total: analysisResults.length,
      ),
    );
  }

  @override
  void acceptResult(BiocentralCommandLog? resultLog) {
    final commandResult = resultLog?.result?.result;
    if (commandResult != null && commandResult is BiocentralDatabaseUpdate) {
      _proteinRepository.acceptDatabaseUpdate(commandResult as BiocentralDatabaseUpdate<BiocentralProtein>);
    }
  }

  @override
  Map<String, dynamic> getConfigMap() {
    return {
      'fileName': _xFile?.name,
      'fileExtension':  _xFile?.extension,
      'importMode': _importMode.name,
    };
  }

  @override
  String get typeName => 'LoadProteinAnalysesFromFileCommand';
}

/*
TODO COLUMN WIZARD
on<ProteinsCommandAddColumnEvent>((event, emit) async {
      final ColumnWizardOperationCommand columnWizardOperationCommand = ColumnWizardOperationCommand(
        database: _proteinRepository,
        newColumnName: event.newColumnName,
        originalColumnName: event.originalColumnName,
        operationHistory: event.operationHistory,
      );
      await columnWizardOperationCommand
          .executeWithLogging(_biocentralProjectRepository, state)
          .forEach((either) async {
        await either.match((l) async {
          emit(l);
        }, (r) async {
          syncWithDatabases(r);
        });
      });
    });
 */

final class ClusterProteinsCommand extends BiocentralCommand<BiocentralDatabaseUpdate<Protein>> {
  final BiocentralProjectRepository _biocentralProjectRepository;
  final BiocentralAPIRepository _apiRepository;
  final ProteinRepository _proteinRepository;

  final double _sequenceIdentityThreshold;
  final DatabaseImportMode _importMode;

  ClusterProteinsCommand({
    required this._biocentralProjectRepository,
    required this._apiRepository,
    required this._proteinRepository,
    this._sequenceIdentityThreshold = 0.3,
    required this._importMode,
  });

  @override
  Stream<BiocentralCommandLog<BiocentralDatabaseUpdate<Protein>>> execute() async* {
    BiocentralCommandLog<BiocentralDatabaseUpdate<Protein>> log = initLog();
    yield log = log.logInfo(information: 'Clustering proteins with pymmseqs..');

    final proteinMap = _proteinRepository.databaseToMap();
    final sequenceData = proteinMap.map((k, v) => MapEntry(k, v.sequence.seq));

    if (proteinMap.isEmpty) {
      yield log.errored(error: 'No protein sequence data available to cluster!');
      return;
    }

    final biocentralAPI = _apiRepository.getBiocentralAPI();

    final biocentralTask = await biocentralAPI.cluster(
      sequenceData: sequenceData,
      sequenceIdentityThreshold: _sequenceIdentityThreshold,
    );

    Map<String, List<String>> clusters = {};
    await for (final (dto, clusterResult) in biocentralTask.run()) {
      if (clusterResult != null) {
        clusters = clusterResult;
      }
    }

    if (clusters.isEmpty) {
      yield log.errored(error: 'Did not receive any cluster assignments!');
      return;
    }

    final Map<String, String> proteinClusterMapping = {};
    clusters.forEach((clusterId, memberIds) {
      for (final memberId in memberIds) {
        proteinClusterMapping[memberId] = clusterId;
      }
    });

    final update = await _proteinRepository.addCustomAttributes(
      'MMseqs2-Cluster-${(_sequenceIdentityThreshold * 100).toInt()}%',
      proteinClusterMapping,
    );

    yield log.finish(
      result: BiocentralCommandResult(update, update.serialize()),
      finalProgress: BiocentralCommandProgress(
        information: 'Finished clustering proteins!',
        current: clusters.length,
        total: clusters.length,
      ),
    );
  }

  @override
  void acceptResult(BiocentralCommandLog? resultLog) {
    final commandResult = resultLog?.result?.result;
    if (commandResult != null && commandResult is BiocentralDatabaseUpdate) {
      _proteinRepository.acceptDatabaseUpdate(commandResult as BiocentralDatabaseUpdate<Protein>);
    }
  }

  @override
  Map<String, dynamic> getConfigMap() {
    return {
      'sequenceIdentityThreshold': _sequenceIdentityThreshold,
      'importMode': _importMode.name,
    };
  }

  @override
  String get typeName => 'ClusterProteinsCommand';
}

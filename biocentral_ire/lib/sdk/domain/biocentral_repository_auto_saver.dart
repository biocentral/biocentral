import 'dart:async';
import 'dart:typed_data';

import 'package:biocentral/biocentral/domain/biocentral_project_repository.dart';
import 'package:biocentral/sdk/util/constants.dart';
import 'package:biocentral/sdk/util/logging.dart';

class BiocentralRepositoryAutoSaver {
  final BiocentralProjectRepository _projectRepository;
  final String _fileName;
  final Type _fileType;
  final Future<String?> Function()? _saveFunctionString;
  final Future<Uint8List?> Function()? _saveFunctionBytes;

  Timer? _debounceTimer;

  bool _saveScheduled = false;

  BiocentralRepositoryAutoSaver({
    required this._projectRepository,
    required this._fileName,
    required this._fileType,
    this._saveFunctionString,
    this._saveFunctionBytes,
  });

  void scheduleSave() {
    _saveScheduled = true;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(Constants.autoSaveDebounceTime, _executeSave);
  }

  Future<void> _executeSave() async {
    if (!_saveScheduled) return;

    try {
      await _projectRepository.handleProjectInternalSave(
        fileName: _fileName,
        type: _fileType,
        contentFunction: _saveFunctionString,
        bytesFunction: _saveFunctionBytes,
      );
    } catch (e) {
      logger.e('Error during auto-save: $e');
    } finally {
      _saveScheduled = false;
    }
  }
}

mixin AutoSaving {
  BiocentralRepositoryAutoSaver get autoSaver;

  void autosave() {
    autoSaver.scheduleSave();
  }

  T withAutoSave<T>(T Function() operation) {
    try {
      return operation();
    } finally {
      autosave();
    }
  }
}

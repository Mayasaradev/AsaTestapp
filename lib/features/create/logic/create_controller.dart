import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/json_validator.dart';
import '../../../data/models/exercise_set.dart';
import '../../../data/repositories/exercise_repository.dart';
import '../../../data/services/github_service.dart';
import '../../../data/services/zip_service.dart';

enum CreateStage { editing, validating, preview, saving, done, error }

/// State alur import: user menempel JSON, validasi, preview, lalu simpan.
class CreateState {
  final String jsonText;
  final CreateStage stage;
  final String? errorMessage;
  final ExerciseSet? preview;
  final int? savedId;

  const CreateState({
    this.jsonText = '',
    this.stage = CreateStage.editing,
    this.errorMessage,
    this.preview,
    this.savedId,
  });

  CreateState copyWith({
    String? jsonText,
    CreateStage? stage,
    String? errorMessage,
    ExerciseSet? preview,
    int? savedId,
    bool clearError = false,
    bool clearPreview = false,
  }) =>
      CreateState(
        jsonText: jsonText ?? this.jsonText,
        stage: stage ?? this.stage,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        preview: clearPreview ? null : (preview ?? this.preview),
        savedId: savedId ?? this.savedId,
      );
}

class CreateController extends Notifier<CreateState> {
  @override
  CreateState build() => const CreateState();

  void updateJson(String text) {
    state = state.copyWith(
      jsonText: text,
      stage: CreateStage.editing,
      clearError: true,
    );
  }

  void validate() {
    state = state.copyWith(stage: CreateStage.validating, clearError: true);
    try {
      final set = JsonValidator.parse(state.jsonText);
      state = state.copyWith(
        stage: CreateStage.preview,
        preview: set,
        clearError: true,
      );
    } on AppException catch (e) {
      state = state.copyWith(
        stage: CreateStage.error,
        errorMessage: e.message,
        clearPreview: true,
      );
    } catch (e) {
      state = state.copyWith(
        stage: CreateStage.error,
        errorMessage: 'Tidak bisa membaca JSON: $e',
        clearPreview: true,
      );
    }
  }

  void validateAndPreview(String raw) {
    state = state.copyWith(jsonText: raw);
    validate();
  }

  Future<void> save() async {
    final preview = state.preview;
    if (preview == null) return;
    state = state.copyWith(stage: CreateStage.saving);
    try {
      final id = await ExerciseRepository().save(preview);
      state = state.copyWith(stage: CreateStage.done, savedId: id);
    } on AppException catch (e) {
      state = state.copyWith(
        stage: CreateStage.error,
        errorMessage: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        stage: CreateStage.error,
        errorMessage: 'Gagal menyimpan latihan: $e',
      );
    }
  }

  Future<void> importFromZipBytes(Uint8List bytes) async {
    state = state.copyWith(stage: CreateStage.validating, clearError: true);
    try {
      final raw = await ZipService.readJsonFromZip(bytes);
      state = state.copyWith(jsonText: raw);
      validate();
    } on AppException catch (e) {
      state = state.copyWith(
        stage: CreateStage.error,
        errorMessage: e.message,
      );
    }
  }

  Future<void> importFromUrl(String url) async {
    state = state.copyWith(stage: CreateStage.validating, clearError: true);
    try {
      final raw = await GithubService.fetchJson(url);
      state = state.copyWith(jsonText: raw);
      validate();
    } on AppException catch (e) {
      state = state.copyWith(
        stage: CreateStage.error,
        errorMessage: e.message,
      );
    }
  }

  void reset() {
    state = const CreateState();
  }
}

final createControllerProvider =
    NotifierProvider<CreateController, CreateState>(CreateController.new);

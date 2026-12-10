import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/errors/app_exception.dart';
import '../models/exercise_set.dart';

/// Hasil ekspor: bytes ZIP siap diunduh plus nama file yang disarankan.
class ExportedZip {
  final Uint8List bytes;
  final String fileName;

  ExportedZip(this.bytes, this.fileName);
}

/// Bungkus latihan ke ZIP atau kupas ZIP menjadi JSON.
class ZipService {
  ZipService._();

  static const String _jsonName = 'exercise.json';

  /// Dipakai saat share/unduh dari UI supaya user bisa pilih lokasi.
  static ExportedZip exportToBytes(ExerciseSet set) {
    final jsonString = jsonEncode(set.toJson());
    final jsonBytes = utf8.encode(jsonString);
    final archive = Archive()
      ..addFile(ArchiveFile(_jsonName, jsonBytes.length, jsonBytes));
    final zipBytes = ZipEncoder().encode(archive)!;
    return ExportedZip(
      Uint8List.fromList(zipBytes),
      '${slugify(set.title)}.zip',
    );
  }

  /// Fallback: simpan langsung ke documents directory perangkat.
  static Future<File> exportToFile(ExerciseSet set) async {
    final exported = exportToBytes(set);
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, exported.fileName));
    await file.writeAsBytes(exported.bytes);
    return file;
  }

  static Future<String> readJsonFromZip(Uint8List bytes) async {
    Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw AppException(AppExceptionType.validation, 'File ZIP rusak.');
    }
    for (final entry in archive) {
      if (entry.isFile && entry.name.toLowerCase().endsWith('.json')) {
        final content = entry.content as List<int>;
        return utf8.decode(content);
      }
    }
    throw AppException(
      AppExceptionType.validation,
      'ZIP tidak berisi file .json. Pastikan ada file exercise.json.',
    );
  }

  static String slugify(String input) {
    final lower = input.toLowerCase().trim();
    final clean = lower.replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    final collapsed = clean.replaceAll(RegExp(r'-+'), '-');
    final trimmed = collapsed.replaceAll(RegExp(r'^-|-$'), '');
    return trimmed.isEmpty ? 'latihan' : trimmed;
  }
}

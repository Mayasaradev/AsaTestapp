import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/errors/app_exception.dart';

/// Mengambil JSON latihan dari URL GitHub publik.
/// Menerima URL biasa (`/blob/`) maupun raw, dan otomatis konversi.
class GithubService {
  GithubService._();

  static const Duration _timeout = Duration(seconds: 15);

  /// Mengubah `github.com/user/repo/blob/branch/file.json`
  /// menjadi `raw.githubusercontent.com/user/repo/branch/file.json`.
  static String toRawUrl(String input) {
    final trimmed = input.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme) {
      throw AppException(AppExceptionType.network, 'URL tidak valid.');
    }

    if (uri.host == 'raw.githubusercontent.com') return trimmed;

    if (uri.host == 'github.com') {
      final segments = uri.pathSegments;
      if (segments.length >= 5 && segments[2] == 'blob') {
        final user = segments[0];
        final repo = segments[1];
        final branch = segments[3];
        final path = segments.skip(4).join('/');
        return 'https://raw.githubusercontent.com/$user/$repo/$branch/$path';
      }
    }

    return trimmed;
  }

  static Future<String> fetchJson(String url) async {
    final rawUrl = toRawUrl(url);
    try {
      final response = await http.get(Uri.parse(rawUrl)).timeout(_timeout);
      if (response.statusCode != 200) {
        throw AppException(
          AppExceptionType.network,
          'HTTP ${response.statusCode}. Pastikan URL publik dan benar.',
        );
      }
      return response.body;
    } on TimeoutException {
      throw AppException(
        AppExceptionType.network,
        'Waktu habis (${_timeout.inSeconds} detik). Periksa koneksi internet.',
      );
    } on SocketException {
      throw AppException(
        AppExceptionType.network,
        'Tidak bisa terhubung. Fitur ini butuh internet.',
      );
    }
  }
}

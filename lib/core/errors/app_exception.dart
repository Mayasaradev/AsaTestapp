enum AppExceptionType { validation, network, storage, unknown }

/// Exception kustom agar layer data bisa melempar error bertipe.
class AppException implements Exception {
  final AppExceptionType type;
  final String message;
  final dynamic details;

  AppException(this.type, this.message, [this.details]);

  @override
  String toString() => 'AppException(${type.name}): $message';
}

export '../exceptions/api_exception.dart';

/// App-level exceptions that are not related to API calls.
/// Reuses API exceptions where applicable for consistency.

class AppPlatformException implements Exception {
  final String message;
  AppPlatformException(this.message);
  
  @override
  String toString() => message;
}

class CacheException extends AppPlatformException {
  CacheException({String message = 'Failed to load from cache'}) : super(message);
}

class StorageException extends AppPlatformException {
  StorageException({String message = 'Storage error occurred'}) : super(message);
}


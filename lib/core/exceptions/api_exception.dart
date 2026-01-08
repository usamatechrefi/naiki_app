
/// Centralized API Exceptions for the Naiki App
/// Handles all network, server, and validation errors consistently.

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException({required this.message, this.statusCode});

  @override
  String toString() => message;
}

/// Thrown when there is No Internet or Connection issues
class NetworkException extends ApiException {
  NetworkException({String message = 'No internet connection'})
      : super(message: message);
}

/// Thrown for Connection Timeouts
class ApiTimeoutException extends ApiException {
  ApiTimeoutException({String message = 'Connection timed out'})
      : super(message: message);
}

/// Thrown for 5xx Server Errors or invalid responses
class ServerException extends ApiException {
  ServerException({String message = 'Server error occurred', int? statusCode})
      : super(message: message, statusCode: statusCode);
}

/// Thrown for 401 Unauthorized Errors
class UnauthorizedException extends ApiException {
  UnauthorizedException({String message = 'Authentication required. Please login.'})
      : super(message: message, statusCode: 401);
}

/// Thrown for 403 Forbidden Errors
class ForbiddenException extends ApiException {
  ForbiddenException({String message = 'Access denied'})
      : super(message: message, statusCode: 403);
}

/// Thrown for 404 Not Found Errors
class NotFoundException extends ApiException {
  NotFoundException({String message = 'Resource not found'})
      : super(message: message, statusCode: 404);
}

/// Thrown for 400 Bad Request / Validation Errors
class ValidationException extends ApiException {
  ValidationException({required String message})
      : super(message: message, statusCode: 400);
}

/// Thrown for Data Parsing / JSON errors
class DataParsingException extends ApiException {
  DataParsingException({String message = 'Failed to process server response'})
      : super(message: message);
}

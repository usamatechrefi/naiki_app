// lib/data/services/donor_recipient_login_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/donar_recipient_login_model.dart';

class DonorRecipientLoginService {
  static const String _baseUrl = 'http://94.130.221.226:8083/api';
  static const bool kEnableApiDebugLogs = true; // Set to false in production

  final http.Client _client;

  DonorRecipientLoginService({http.Client? client})
      : _client = client ?? http.Client();

  /// Login with CNIC
  /// POST /api/Auth/login
  Future<DonorRecipientLoginResponse> login({
    required String cnic,
  }) async {
    final request = DonorRecipientLoginRequest(cnic: cnic);

    // Client-side validation
    if (!request.isValidCnic) {
      throw ApiValidationException('Invalid CNIC format. Must be 13 numeric digits.');
    }

    final url = Uri.parse('$_baseUrl/Auth/login');
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final body = jsonEncode(request.toJson());

    // Debug logging
    if (kEnableApiDebugLogs) {
      print('--- [API][REQUEST] POST $url ---');
      print('[HEADERS]: $headers');
      print('[BODY]: $body');
      print('[CURL]: curl -X POST -H "Content-Type: application/json" -d \'$body\' \'$url\'');
    }

    try {
      final response = await _client.post(
        url,
        headers: headers,
        body: body,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw NetworkException('Connection timeout. Please check your internet connection.');
        },
      );

      if (kEnableApiDebugLogs) {
        print('--- [API][RESPONSE] [${response.statusCode}] ---');
        print('[BODY]: ${response.body}');
      }

      // Handle success responses
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = _decode(response.body);
        if (data == null) {
          throw FormatException('Empty or invalid response from server');
        }
        return DonorRecipientLoginResponse.fromJson(data);
      }

      // Handle error responses (4xx, 5xx)
      return _handleErrorResponse(response);

    } on http.ClientException catch (e) {
      if (kEnableApiDebugLogs) print('[API][ERROR] ClientException: $e');
      throw NetworkException('Network error: ${e.message}');
    } on FormatException catch (e) {
      if (kEnableApiDebugLogs) print('[API][ERROR] FormatException: $e');
      throw ApiValidationException('Invalid response format from server');
    } catch (e, stack) {
      if (kEnableApiDebugLogs) {
        print('[API][ERROR] Exception: $e');
        print(stack);
      }
      rethrow; // Preserve original exception type
    }
  }

  /// Handle HTTP error responses
  DonorRecipientLoginResponse _handleErrorResponse(http.Response response) {
    final data = _decode(response.body);
    
    // Extract error message from response
    String errorMessage = 'Login failed';
    if (data != null) {
      errorMessage = data['message']?.toString() ?? 
                     data['error']?.toString() ?? 
                     'Login failed with status: ${response.statusCode}';
    }

    // Throw typed exception based on status code
    if (response.statusCode >= 400 && response.statusCode < 500) {
      throw ApiValidationException(errorMessage);
    } else if (response.statusCode >= 500) {
      throw ServerException('Server error (${response.statusCode}). Please try again later.');
    } else {
      throw ApiException('Unexpected response: ${response.statusCode}');
    }
  }

  /// Safely decode JSON
  Map<String, dynamic>? _decode(String source) {
    try {
      return jsonDecode(source);
    } catch (_) {
      return null;
    }
  }

  /// Cancel any pending requests (called on dispose)
  void cancelRequests() {
    _client.close();
  }
}

// ========== CUSTOM EXCEPTIONS ==========

/// Base exception for API errors
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

/// Validation error (4xx responses)
class ApiValidationException extends ApiException {
  ApiValidationException(super.message);
}

/// Network/connection error
class NetworkException extends ApiException {
  NetworkException(super.message);
}

/// Server error (5xx responses)
class ServerException extends ApiException {
  ServerException(super.message);
}

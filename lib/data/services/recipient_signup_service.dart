import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/recipient_signup_model.dart';
import '../models/signup_response_model.dart';

// Riverpod provider for RecipientSignupService
// Usage: ref.read(recipientSignupServiceProvider)
final recipientSignupServiceProvider = Provider<RecipientSignupService>((ref) {
  return RecipientSignupService();
});

// Service class for Recipient Signup API operations
class RecipientSignupService {
  static const String _baseUrl = 'http://94.130.221.226:8083/api';
  static const String _registerEndpoint = '/register';

  final http.Client _client;

  RecipientSignupService({http.Client? client}) : _client = client ?? http.Client();

  // Signs up a recipient user
  Future<SignupResponse> signupRecipient(RecipientSignupRequest request) async {
    const bool kEnableApiDebugLogs = true; // Set to false in production
    final url = Uri.parse('$_baseUrl$_registerEndpoint');
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final body = jsonEncode(request.toJson());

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
          throw Exception('Connection timeout. Please check your internet connection.');
        },
      );

      if (kEnableApiDebugLogs) {
        print('--- [API][RESPONSE] [${response.statusCode}] ---');
        print('[BODY]: ${response.body}');
      }

      // Parse response based on status code
      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        return SignupResponse.fromJson(jsonResponse);
      } else {
        // Handle all non-success codes (4xx, 5xx)
        return _handleErrorResponse(response);
      }
    } on FormatException catch (e) {
      if (kEnableApiDebugLogs) print('[API][ERROR] FormatException: $e');
      return SignupResponse(
        success: false,
        message: 'Invalid response format from server.',
        data: null,
      );
    } on http.ClientException catch (e) {
      if (kEnableApiDebugLogs) print('[API][ERROR] ClientException: $e');
      return SignupResponse(
        success: false,
        message: 'Network error: ${e.message}',
        data: null,
      );
    } catch (e, stack) {
      if (kEnableApiDebugLogs) {
        print('[API][ERROR] Exception: $e');
        print(stack);
      }
      return _handleGenericError(e);
    }
  }

  // Handles HTTP error responses (4xx status codes)
  SignupResponse _handleErrorResponse(http.Response response) {
    try {
      final Map<String, dynamic> errorData = jsonDecode(response.body);

      // Try to extract error message from response
      String errorMessage = 'Registration failed (${response.statusCode})';

      if (errorData['message'] != null) {
        errorMessage = errorData['message'].toString();
      } else if (errorData['error'] != null) {
        errorMessage = errorData['error'].toString();
      }

      return SignupResponse(
        success: false,
        message: errorMessage,
        data: null,
      );
    } catch (_) {
      // If JSON parsing fails, return generic error
      return SignupResponse(
        success: false,
        message: 'Registration failed with status: ${response.statusCode}',
        data: null,
      );
    }
  }

  // Handles generic exceptions
  SignupResponse _handleGenericError(Object error) {
    String errorMessage = 'An unexpected error occurred.';

    if (error.toString().contains('SocketException') ||
        error.toString().contains('Connection')) {
      errorMessage = 'No internet connection. Please check your network.';
    } else if (error.toString().contains('timeout')) {
      errorMessage = 'Connection timeout. Please try again.';
    } else if (error.toString().contains('HandshakeException')) {
      errorMessage = 'Security certificate validation failed.';
    } else {
      errorMessage = 'Error: ${error.toString()}';
    }

    return SignupResponse(
      success: false,
      message: errorMessage,
      data: null,
    );
  }

  // Dispose method to close HTTP client
  void dispose() {
    _client.close();
  }
}
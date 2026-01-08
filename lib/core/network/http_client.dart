import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../platform/secure_storage.dart';
import 'api_base.dart';
import '../exceptions/api_exception.dart';

class HttpClient {
  final http.Client _client;

  HttpClient({http.Client? client}) : _client = client ?? http.Client();

  /// Perform a GET request
  /// [requiresAuth] - If true, throws error if no token found. Default is false.
  Future<Map<String, dynamic>> get(String endpoint, {bool requiresAuth = false}) async {
    final url = Uri.parse('${ApiBase.baseUrl}$endpoint');
    final token = await TokenStorage.getToken();
    
    if (requiresAuth && token == null) {
      throw UnauthorizedException(message: 'Authentication required. Please login.');
    }

    final headers = {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    if (ApiBase.enableLogs) {
      print('--- [HTTP][GET]: $url ---');
      print('Headers: $headers');
    }

    try {
      final response = await _client.get(
        url,
        headers: headers,
      ).timeout(ApiBase.connectTimeout);

      if (ApiBase.enableLogs) {
        print('--- [HTTP][${response.statusCode}] $url ---');
        print('Response: ${response.body}');
      }

      return _handleResponse(response);
    } catch (e) {
      if (ApiBase.enableLogs) print('[HTTP][ERROR]: $e');
      if (e is ApiException) rethrow;
      _handleException(e);
      throw ApiException(message: 'Unknown Error');
    }
  }

  /// Perform a POST request
  /// [requiresAuth] - If true, throws error if no token found. Default is false (opportunistic auth).
  Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> body, {bool requiresAuth = false}) async {
    final url = Uri.parse('${ApiBase.baseUrl}$endpoint');
    final token = await TokenStorage.getToken();
    
    if (requiresAuth && token == null) {
      throw UnauthorizedException(message: 'Authentication required. Please login.');
    }

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final jsonBody = jsonEncode(body);

    if (ApiBase.enableLogs) {
      print('--- [HTTP][POST]: $url ---');
      print('Headers: $headers');
      print('Body: $jsonBody');
    }

    try {
      final response = await _client.post(
        url,
        headers: headers,
        body: jsonBody,
      ).timeout(ApiBase.connectTimeout);

      if (ApiBase.enableLogs) {
        print('--- [HTTP][${response.statusCode}] $url ---');
        print('Response: ${response.body}');
      }

      return _handleResponse(response);
    } catch (e) {
      if (ApiBase.enableLogs) print('[HTTP][ERROR]: $e');
      if (e is ApiException) rethrow; // Pass specific API errors up
      _handleException(e);
      throw ApiException(message: 'Unknown Error'); // Should be unreachable after _handleException
    }
  }

  /// Perform a Multipart POST request
  Future<Map<String, dynamic>> multipartPost(
    String endpoint, {
    required Map<String, String> fields,
    List<MultipartFile>? files,
    bool requiresAuth = false,
  }) async {
    final url = Uri.parse('${ApiBase.baseUrl}$endpoint');
    final token = await TokenStorage.getToken();

    if (requiresAuth && token == null) {
      throw UnauthorizedException(
          message: 'Authentication required. Please login.');
    }

    final request = http.MultipartRequest('POST', url);

    // Add Headers
    request.headers['Accept'] = 'application/json';
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    // Add Text Fields
    request.fields.addAll(fields);

    // Add Files
    if (files != null) {
      for (var file in files) {
        request.files.add(
          await http.MultipartFile.fromPath(
            file.fieldName,
            file.file.path,
          ),
        );
      }
    }

    if (ApiBase.enableLogs) {
      print('--- [HTTP][MULTIPART]: $url ---');
      print('Fields: $fields');
      if (files != null) {
        print('Files: ${files.map((e) => e.fieldName).toList()}');
      }
    }

    try {
      final streamedResponse =
          await _client.send(request).timeout(ApiBase.connectTimeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (ApiBase.enableLogs) {
        print('--- [HTTP][${response.statusCode}] $url ---');
        print('Response: ${response.body}');
      }

      return _handleResponse(response);
    } catch (e) {
      if (ApiBase.enableLogs) print('[HTTP][ERROR]: $e');
      if (e is ApiException) rethrow;
      _handleException(e);
      throw ApiException(message: 'Unknown Error');
    }
  }

  /// Handle API Responses
  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode == 302) {
      throw ServerException(
        message: 'Server requested a redirect (302) to "${response.headers['location']}". Check endpoint URL.',
        statusCode: 302,
      );
    }

    final body = response.body;
    Map<String, dynamic> data;
    try {
      data = body.isNotEmpty ? jsonDecode(body) as Map<String, dynamic> : {};
    } catch (_) {
      throw ServerException(message: 'Invalid JSON response from server', statusCode: response.statusCode);
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      // Check for specific backend error messages that indicate auth failure even with 200 OK
      if (data['success'] == false && 
          (data['message']?.toString().contains('Invalid token') == true || 
           data['message']?.toString().contains('userId missing') == true)) {
        throw UnauthorizedException(message: data['message'].toString());
      }
      return data;
    } else if (response.statusCode == 400) {
       // Extract Validation Error
      String msg = 'Validation Failed';
      if (data['message'] != null) msg = data['message'].toString();
      else if (data['errors'] != null) msg = data['errors'].toString();
      throw ValidationException(message: msg);
    } else if (response.statusCode == 401) {
      throw UnauthorizedException();
    } else if (response.statusCode == 403) {
      throw ForbiddenException(message: data['message']?.toString() ?? 'Access denied');
    } else if (response.statusCode == 404) {
      throw NotFoundException(message: data['message']?.toString() ?? 'Resource not found');
    } else {
      String msg = 'Request failed (${response.statusCode})';
      if (data['message'] != null) msg = data['message'].toString();
      else if (data['error'] != null) msg = data['error'].toString();
      throw ServerException(message: msg, statusCode: response.statusCode);
    }
  }
  
  void _handleException(dynamic e) {
    if (e is SocketException) {
      throw NetworkException(message: 'No internet connection');
    } else if (e is TimeoutException) {
      throw ApiTimeoutException(message: 'Connection timed out');
    } else if (e is FormatException) {
       throw DataParsingException(message: 'Invalid response format');
    } else {
      throw ApiException(message: e.toString());
    }
  }
}

class MultipartFile {
  final String fieldName;
  final File file;

  MultipartFile({required this.fieldName, required this.file});
}

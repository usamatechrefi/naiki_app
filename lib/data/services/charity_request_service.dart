
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_base.dart';
import '../../core/exceptions/api_exception.dart';
import '../../core/platform/secure_storage.dart';
import '../models/charity_request_model.dart';

// Provider
// LOOSE COUPLING: Defines a Provider for the Service, allowing the app to consume the service via Riverpod's DI container rather than direct instantiation.
final charityRequestServiceProvider = Provider<CharityRequestService>((ref) {
  return CharityRequestService();
});

class CharityRequestService {
  /// Create a new Donation Request
  Future<CharityRequestResponse> createDonationRequest(CreateCharityRequest request) async {
    final url = Uri.parse('${ApiBase.baseUrl}${ApiEndpoints.donationRequests}');
    
    // Get Token
    final token = await TokenStorage.getToken();
    if (token == null) {
      throw UnauthorizedException(message: 'Authentication required. Please login.');
    }

    // Create Multipart Request
    final multipartRequest = http.MultipartRequest('POST', url);
    
    // Headers
    multipartRequest.headers.addAll({
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });

    // Fields (Flattened for Form-Data)
    // Using PascalCase to match Postman screenshot exactly
    multipartRequest.fields['RequestTypeId'] = request.requestTypeId.toString();
    multipartRequest.fields['Story'] = request.story;
    multipartRequest.fields['Description'] = request.story; // Sending story as Description too, based on screenshot
    multipartRequest.fields['TargetAmount'] = request.targetAmount.toString();
    multipartRequest.fields['CityId'] = request.cityId.toString();

    // Bank Details (Dot Notation for Nested Object in Form-Data)
    if (request.accountNumber != null) {
      multipartRequest.fields['BankAccount.AccountNumber'] = request.accountNumber!;
      multipartRequest.fields['BankAccount.BankTypeId'] = (request.bankTypeId ?? 1).toString();
      multipartRequest.fields['BankAccount.AccountTitle'] = request.accountTitle ?? 'Unknown';
    } else if (request.bankAccountId != null) {
       multipartRequest.fields['BankAccountId'] = request.bankAccountId.toString();
    }

    // Unified File Upload (Images & Voice in same Documents array)
    int fileIndex = 0;

    // 1. Add Images (Using dynamic DocumentTypeId from state)
    if (request.documents.isNotEmpty) {
      for (final docEntry in request.documents) {
        if (docEntry.isNotEmpty) {
          final parts = docEntry.split('|');
          if (parts.length >= 2) {
            final docTypeId = parts[0];
            final docPath = parts[1];
            final docFile = File(docPath);
            if (await docFile.exists()) {
              multipartRequest.fields['Documents[$fileIndex].DocumentTypeId'] = docTypeId;
              multipartRequest.files.add(await http.MultipartFile.fromPath(
                'Documents[$fileIndex].File',
                docPath,
                contentType: MediaType('image', 'jpeg'),
              ));
              fileIndex++;
            }
          }
        }
      }
    }

    // 2. Add Voice Recording (No DocumentTypeId sent for audio as per requirement)
    if (request.voice != null && request.voice!.isNotEmpty) {
      final voiceFile = File(request.voice!);
      if (await voiceFile.exists()) {
        // Explicitly NOT sending DocumentTypeId for audio so backend can store it as NULL
        multipartRequest.files.add(await http.MultipartFile.fromPath(
          'Documents[$fileIndex].File',
          request.voice!,
          contentType: MediaType('audio', 'm4a'),
        ));
        fileIndex++;
      }
    }

    try {
      if (ApiBase.enableLogs) {
        print('--- [HTTP][MULTIPART]: $url ---');
        print('Headers: ${multipartRequest.headers.keys}'); // Log keys for safety
        print('Fields: ${multipartRequest.fields}');
        print('Files: ${multipartRequest.files.map((f) => '${f.field} (${f.filename})').toList()}');
      }

      final streamedResponse = await multipartRequest.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (ApiBase.enableLogs) {
        print('--- [HTTP][${response.statusCode}] $url ---');
        print('Response Body: ${response.body}');
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) return CharityRequestResponse(success: true, message: 'Success (Empty Response)');
        final data = jsonDecode(response.body);
        return CharityRequestResponse.fromJson(data);
      } else {
        // Handle Error
        String msg = 'Request failed (${response.statusCode})';
        Map<String, dynamic>? data;
        
        if (response.body.isNotEmpty) {
          try {
            data = jsonDecode(response.body);
            if (data?['message'] != null) msg = data!['message'].toString();
            else if (data?['error'] != null) msg = data!['error'].toString();
            if (data?['errors'] != null) msg += "\nValidation Errors: ${data!['errors']}";
          } catch (_) {
            msg = 'Error ${response.statusCode}: ${response.body}';
          }
        } else {
          msg = 'Server returned ${response.statusCode} with an empty body.';
        }

        if (response.statusCode == 401) {
          print('[AUTH_ERROR]: Received 401. Token might be expired or invalid.');
          throw UnauthorizedException(message: 'Your session has expired. Please login again.');
        }
        if (response.statusCode == 400) throw ValidationException(message: msg);

        throw ServerException(message: msg, statusCode: response.statusCode);
      }

    } catch (e) {
      if (ApiBase.enableLogs) print('[HTTP][ERROR]: $e');
      rethrow;
    }
  }
}

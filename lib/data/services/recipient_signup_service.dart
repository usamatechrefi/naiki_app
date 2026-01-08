
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/http_client.dart';
import '../models/recipient_signup_model.dart';
import '../models/signup_response_model.dart';

final recipientSignupServiceProvider = Provider<RecipientSignupService>((ref) {
  return RecipientSignupService();
});

class RecipientSignupService {
  final HttpClient _http = HttpClient();
  static const String _registerEndpoint = '/register';

  // Signs up a recipient user
  // Exception handling is centralized in HttpClient and AuthNotifier.
  Future<SignupResponse> signupRecipient(RecipientSignupRequest request) async {
    final fields = request.toMap();

    fields['userDocuments[0].userDocumentTypeId'] = request.selfieTypeId.toString();
    fields['userDocuments[1].userDocumentTypeId'] = request.cnicFrontTypeId.toString();
    fields['userDocuments[2].userDocumentTypeId'] = request.cnicBackTypeId.toString();

    final files = [
      MultipartFile(
          fieldName: 'userDocuments[0].file', file: request.selfie),
      MultipartFile(
          fieldName: 'userDocuments[1].file', file: request.cnicFront),
      MultipartFile(
          fieldName: 'userDocuments[2].file', file: request.cnicBack),
    ];

    final responseData = await _http.multipartPost(
      _registerEndpoint,
      fields: fields,
      files: files,
    );
    return SignupResponse.fromJson(responseData);
  }
}
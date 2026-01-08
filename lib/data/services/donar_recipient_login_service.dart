
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/exceptions/api_exception.dart';
import '../../core/network/http_client.dart';
import '../models/donar_recipient_login_model.dart';

final loginServiceProvider = Provider<DonorRecipientLoginService>((ref) {
  return DonorRecipientLoginService();
});

class DonorRecipientLoginService {
  final HttpClient _http = HttpClient();
  static const String _loginEndpoint = '/Auth/login';

  /// Login with CNIC
  /// Redundant try-catch removed as HttpClient handles ApiException centralization.
  Future<DonorRecipientLoginResponse> login({required String cnic}) async {
    final request = DonorRecipientLoginRequest(cnic: cnic);
    
    if (!request.isValidCnic) {
       throw ValidationException(message: 'Invalid CNIC format. Must be 13 digits.');
    }

    final responseData = await _http.post(_loginEndpoint, request.toJson());
    return DonorRecipientLoginResponse.fromJson(responseData);
  }
}


import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/http_client.dart';
import '../models/verify_otp_model.dart';
import 'package:http/http.dart' as http; // Kept for constructor signature compatibility if needed, though unused in logic

final otpVerificationServiceProvider = Provider<OtpVerificationService>((ref) {
  return OtpVerificationService();
});

class OtpVerificationService {
  final HttpClient _http = HttpClient();
  static const String _verifyOtpEndpoint = '/Auth/Otp';

  // Constructor kept compatible with existing DI if any, 
  // but we use internal HttpClient now
  OtpVerificationService([http.Client? client]);

  Future<VerifyOtpResponse> verifyOtp(VerifyOtpRequest request) async {
    try {
      final responseData = await _http.post(_verifyOtpEndpoint, request.toJson());
      return VerifyOtpResponse.fromJson(responseData);
    } catch (e) {
      rethrow;
    }
  }
}
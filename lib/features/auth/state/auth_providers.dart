// lib/features/auth/state/auth_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/services/donar_recipient_login_service.dart';
import '../../../data/services/donar_signup_service.dart';
import '../../../data/services/recipient_signup_service.dart';
import 'auth_notifier.dart';

// ========== OTP VALIDATOR ==========
final otpValidatorProvider = Provider<OtpValidator>((ref) => OtpValidator());

class OtpValidator {
  // Validate OTP (can be extended with more rules)
  bool validate(String otp) => otp.trim().length == 6;

  // Validate 4-digit OTP
  bool validate4Digit(String otp) => otp.trim().length == 4;

  // Validate OTP with custom length
  bool validateWithLength(String otp, int length) => otp.trim().length == length;
}

// ========== LOGIN SERVICE PROVIDER ==========
final loginServiceProvider = Provider<DonorRecipientLoginService>((ref) {
  return DonorRecipientLoginService();
});

// ========== AUTH NOTIFIER PROVIDER ==========
final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final donorService = ref.read(donorSignupServiceProvider);
  final recipientService = ref.read(recipientSignupServiceProvider);
  final loginService = ref.read(loginServiceProvider);

  return AuthNotifier(donorService, recipientService, loginService);
});

// ========== CONVENIENCE PROVIDERS FOR UI ==========

// Access loading state directly
final isAuthLoadingProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).isLoading;
});

// Access error message directly
final authErrorProvider = Provider<String?>((ref) {
  return ref.watch(authNotifierProvider).error;
});

// Check if user has error
final hasAuthErrorProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).hasError;
});

// Access signup response
final signupResponseProvider = Provider((ref) {
  return ref.watch(authNotifierProvider).signupResponse;
});

// Access login response
final loginResponseProvider = Provider((ref) {
  return ref.watch(authNotifierProvider).loginResponse;
});

// Check if user has successfully signed up
final hasSignedUpProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).hasSignedUp;
});

// Check if user has successfully logged in
final hasLoggedInProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).hasLoggedIn;
});

// Check if OTP is required after login
final isOtpRequiredProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).isOtpRequired;
});

// Get OTP code from login response
final otpCodeProvider = Provider<String>((ref) {
  return ref.watch(authNotifierProvider).otpCode;
});

// Get CNIC from login response
final loginCnicProvider = Provider<String>((ref) {
  return ref.watch(authNotifierProvider).loginCnic;
});
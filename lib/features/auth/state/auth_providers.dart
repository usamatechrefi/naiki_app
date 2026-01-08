// lib/features/auth/state/auth_providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/verify_otp_model.dart';
import '../../../data/services/donar_recipient_login_service.dart';
import '../../../data/services/donar_signup_service.dart';
import '../../../data/services/recipient_signup_service.dart';
import '../../../data/services/otp_service.dart';
import 'auth_notifier.dart';

// ========== OTP VALIDATOR ==========
final otpValidatorProvider = Provider<OtpValidator>((ref) => OtpValidator());

class OtpValidator {
  /// Validate 6-digit OTP
  bool validate(String otp) => otp.trim().length == 6;

  /// Validate 4-digit OTP
  bool validate4Digit(String otp) => otp.trim().length == 4;

  /// Validate OTP with custom length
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
  final otpService = ref.read(otpVerificationServiceProvider);

  return AuthNotifier(donorService, recipientService, loginService, otpService, ref);
});

// ========== CONVENIENCE PROVIDERS FOR UI ==========

/// Access loading state directly
final isAuthLoadingProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).isLoading;
});

/// Access error message directly
final authErrorProvider = Provider<String?>((ref) {
  return ref.watch(authNotifierProvider).error;
});

/// Check if user has error
final hasAuthErrorProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).hasError;
});

/// Access signup response
final signupResponseProvider = Provider((ref) {
  return ref.watch(authNotifierProvider).signupResponse;
});

/// Access login response
final loginResponseProvider = Provider((ref) {
  return ref.watch(authNotifierProvider).loginResponse;
});

/// Check if user has successfully signed up
final hasSignedUpProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).hasSignedUp;
});

/// Check if user has successfully logged in
final hasLoggedInProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).hasLoggedIn;
});

// ========== SIGNUP OTP PROVIDERS ==========

/// Check if OTP is required after signup
final isOtpRequiredForSignupProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).isOtpRequiredForSignup;
});

/// Get OTP code from signup response
final signupOtpCodeProvider = Provider<String>((ref) {
  return ref.watch(authNotifierProvider).signupOtpCode;
});

/// Get CNIC from signup response
final signupCnicProvider = Provider<String>((ref) {
  return ref.watch(authNotifierProvider).signupCnic;
});

// ========== LOGIN OTP PROVIDERS ==========

/// Check if OTP is required after login
final isOtpRequiredForLoginProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).isOtpRequiredForLogin;
});

/// Get OTP code from login response
final loginOtpCodeProvider = Provider<String>((ref) {
  return ref.watch(authNotifierProvider).loginOtpCode;
});

/// Get CNIC from login response
final loginCnicProvider = Provider<String>((ref) {
  return ref.watch(authNotifierProvider).loginCnic;
});

/// Get Phone from login response
final loginPhoneProvider = Provider<String>((ref) {
  return ref.watch(authNotifierProvider).loginPhone;
});

// ========== LEGACY PROVIDERS (for backward compatibility) ==========

/// Legacy: Check if OTP is required (checks login)
@Deprecated('Use isOtpRequiredForLoginProvider or isOtpRequiredForSignupProvider instead')
final isOtpRequiredProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).isOtpRequiredForLogin;
});

/// Legacy: Get OTP code (from login)
@Deprecated('Use loginOtpCodeProvider or signupOtpCodeProvider instead')
final otpCodeProvider = Provider<String>((ref) {
  return ref.watch(authNotifierProvider).loginOtpCode;
});

// ========== VERIFY OTP RESPONSE & ROLE PROVIDERS ==========

/// Access the successful OTP verification response (Token, UserType, etc.)
final verifyOtpResponseProvider = Provider<VerifyOtpResponse?>((ref) {
  return ref.watch(authNotifierProvider).verifyOtpResponse;
});

/// Get the User Type Name (e.g., "Donor", "Recipient") directly from the verified response
final loggedInUserRoleProvider = Provider<String?>((ref) {
  return ref.watch(authNotifierProvider).verifyOtpResponse?.userTypeName;
});
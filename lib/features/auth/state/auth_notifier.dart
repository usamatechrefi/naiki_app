// lib/features/auth/state/auth_notifier.dart
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/platform/app_storage.dart';
import '../../../core/platform/secure_storage.dart';
import '../../../data/models/donar_recipient_login_model.dart';
import '../../../data/models/donar_signup_model.dart';
import '../../../data/models/recipient_signup_model.dart';
import '../../../data/models/signup_response_model.dart';
import '../../../data/services/donar_recipient_login_service.dart';
import '../../../data/services/donar_signup_service.dart';
import '../../../data/services/recipient_signup_service.dart';
import '../../../data/models/verify_otp_model.dart';
import '../../../data/services/otp_service.dart';
import '../../../data/services/otp_service.dart';
import '../../common/state/document_types_provider.dart';
import '../../../core/exceptions/api_exception.dart';
import 'auth_session_provider.dart';


// ========== AUTH STATE ==========
class AuthState {
  final bool isLoading;
  final String? error;
  final SignupResponse? signupResponse;
  final DonorRecipientLoginResponse? loginResponse;
  final VerifyOtpResponse? verifyOtpResponse;

  const AuthState({
    this.isLoading = false,
    this.error,
    this.signupResponse,
    this.loginResponse,
    this.verifyOtpResponse,
  });

  factory AuthState.initial() => const AuthState();

  AuthState copyWith({
    bool? isLoading,
    String? error,
    SignupResponse? signupResponse,
    DonorRecipientLoginResponse? loginResponse,
    VerifyOtpResponse? verifyOtpResponse,
    bool clearError = false,
    bool clearSignupResponse = false,
    bool clearLoginResponse = false,
    bool clearVerifyOtpResponse = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      signupResponse: clearSignupResponse ? null : (signupResponse ?? this.signupResponse),
      loginResponse: clearLoginResponse ? null : (loginResponse ?? this.loginResponse),
      verifyOtpResponse: clearVerifyOtpResponse ? null : (verifyOtpResponse ?? this.verifyOtpResponse),
    );
  }

  // ========== HELPER GETTERS ==========

  /// Check if user has successfully signed up
  bool get hasSignedUp => signupResponse?.success ?? false;

  /// Check if user has successfully logged in
  bool get hasLoggedIn => loginResponse != null;

  /// Check if OTP is required after signup
  bool get isOtpRequiredForSignup => signupResponse?.data?.isOtpRequired ?? false;

  /// Check if OTP is required after login
  bool get isOtpRequiredForLogin => loginResponse?.isOtpRequired ?? false;

  /// Get OTP code from signup response
  String get signupOtpCode => signupResponse?.data?.message ?? '';

  /// Get CNIC from signup response
  String get signupCnic => signupResponse?.data?.cnic ?? '';

  /// Get OTP code from login response
  String get loginOtpCode => loginResponse?.message ?? '';

  /// Get CNIC from login response
  String get loginCnic => loginResponse?.cnic ?? '';

  /// Get phone from login response
  String get loginPhone => loginResponse?.phone ?? '';

  /// Check if there's an active error
  bool get hasError => error != null && error!.isNotEmpty;
}

// ========== AUTH NOTIFIER ==========
class AuthNotifier extends StateNotifier<AuthState> {
  final DonorSignupService _donorService;
  final RecipientSignupService _recipientService;
  final DonorRecipientLoginService _loginService;
  final OtpVerificationService _otpService;
  final Ref _ref;

  AuthNotifier(
      this._donorService,
      this._recipientService,
      this._loginService,
      this._otpService,
      this._ref,
      ) : super(AuthState.initial());

  // ========== LOGIN FLOW ==========

  /// Login with CNIC
  /// Returns true if successful, false otherwise
  Future<bool> login({required String cnic}) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearLoginResponse: true,
    );

    try {
      // Format CNIC (remove dashes if any)
      final formattedCnic = cnic.replaceAll('-', '').trim();

      // Validate CNIC format
      if (!RegExp(r'^\d{13}$').hasMatch(formattedCnic)) {
        state = state.copyWith(
          isLoading: false,
          error: 'CNIC must be 13 digits',
        );
        return false;
      }

      // Call login API
      final response = await _loginService.login(cnic: formattedCnic);

      // Update state with login response
      state = state.copyWith(
        isLoading: false,
        loginResponse: response,
      );

      return true;
    } catch (e) {
      final errorMsg = _extractErrorMessage(e);

      state = state.copyWith(
        isLoading: false,
        error: errorMsg,
      );

      return false;
    }
  }

  // ========== SIGNUP FLOWS ==========

  /// Signup flow for Donor
  /// Signup flow for Donor
  Future<bool> signupDonor({
    required String fullName,
    required String email,
    required String phone,
    required String cnic,
    required String sourceOfIncome,
    required File cnicFront,
    required File cnicBack,
    required File selfie,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSignupResponse: true,
    );

    try {
      // 1. Ensure Document Types are loaded
      final docTypesNotifier = _ref.read(userDocumentTypesProvider.notifier);
      var docTypesState = _ref.read(userDocumentTypesProvider);
      
      if (docTypesState.items.isEmpty) {
        await docTypesNotifier.fetchDocumentTypes();
        docTypesState = _ref.read(userDocumentTypesProvider);
        
        if (docTypesState.items.isEmpty) {
          throw ApiException(message: "Failed to load document types configuration.");
        }
      }

      // 2. Get IDs
      final selfieId = docTypesNotifier.getTypeId('Selfie');
      final frontId = docTypesNotifier.getTypeId('CnicFront');
      final backId = docTypesNotifier.getTypeId('CnicBack');

      if (selfieId == null || frontId == null || backId == null) {
         throw ApiException(message: "Required document types missing from server configuration.");
      }

      // Format data for API
      final formattedCnic = cnic.replaceAll('-', '');
      final formattedPhone = phone.startsWith('92') ? phone : '92$phone';

      final request = DonorSignupRequest(
        fullName: fullName,
        cnic: formattedCnic,
        phone: formattedPhone,
        email: email,
        cityId: 1,
        countryId: 1,
        sourceOfIncomeId: int.tryParse(sourceOfIncome) ?? 1,
        cnicBack: cnicBack,
        cnicFront: cnicFront,
        selfie: selfie,
        selfieTypeId: selfieId,
        cnicFrontTypeId: frontId,
        cnicBackTypeId: backId,
      );

      final response = await _donorService.signupDonor(request);

      if (response.success) {
        state = state.copyWith(
          isLoading: false,
          signupResponse: response,
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.message,
        );
        return false;
      }
    } catch (e) {
      final errorMsg = _extractErrorMessage(e);
      state = state.copyWith(isLoading: false, error: errorMsg);
      return false;
    }
  }

  /// Signup flow for Recipient
  Future<bool> signupRecipient({
    required String fullName,
    required String email,
    required String phone,
    required String cnic,
    required String dob,
    required int maritalStatusId,
    required File cnicFront,
    required File cnicBack,
    required File selfie,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSignupResponse: true,
    );

    try {
      // 1. Ensure Document Types are loaded
      final docTypesNotifier = _ref.read(userDocumentTypesProvider.notifier);
      // We can't access state directly safely without listening usually, but reading notifier is fine.
      // Better to check current value from provider
      var docTypesState = _ref.read(userDocumentTypesProvider);
      
      if (docTypesState.items.isEmpty) {
        await docTypesNotifier.fetchDocumentTypes();
        docTypesState = _ref.read(userDocumentTypesProvider);
        
        if (docTypesState.items.isEmpty) {
          throw ApiException(message: "Failed to load document types configuration.");
        }
      }

      // 2. Get IDs
      final selfieId = docTypesNotifier.getTypeId('Selfie');
      final frontId = docTypesNotifier.getTypeId('CnicFront');
      final backId = docTypesNotifier.getTypeId('CnicBack');

      if (selfieId == null || frontId == null || backId == null) {
         throw ApiException(message: "Required document types missing from server configuration.");
      }

      // Format data for API
      final formattedCnic = cnic.replaceAll('-', '');
      final formattedPhone = phone.startsWith('92') ? phone : '92$phone';

      // Convert DD/MM/YYYY to ISO 8601
      String formattedDob = dob;
      try {
        if (dob.contains('/')) {
          final parts = dob.split('/');
          if (parts.length == 3) {
            final day = int.parse(parts[0]);
            final month = int.parse(parts[1]);
            final year = int.parse(parts[2]);
            final date = DateTime(year, month, day);
            formattedDob = date.toIso8601String();
          }
        }
      } catch (e) {
        debugPrint("Date parsing error: $e");
      }

      final request = RecipientSignupRequest(
        fullName: fullName,
        cnic: formattedCnic,
        phone: formattedPhone,
        email: email,
        dateOfBirth: formattedDob,
        maritalStatusId: maritalStatusId,
        districtId: 1,
        cnicBack: cnicBack,
        cnicFront: cnicFront,
        selfie: selfie,
        selfieTypeId: selfieId,
        cnicFrontTypeId: frontId,
        cnicBackTypeId: backId,
      );

      final response = await _recipientService.signupRecipient(request);

      if (response.success) {
        state = state.copyWith(
          isLoading: false,
          signupResponse: response,
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.message,
        );
        return false;
      }
    } catch (e) {
      final errorMsg = _extractErrorMessage(e);
      state = state.copyWith(isLoading: false, error: errorMsg);
      return false;
    }
  }


  // ========== OTP VERIFICATION ==========

  Future<bool> verifyOtp({
    required String cnic,
    required String otp,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );

    try {
      final request = VerifyOtpRequest(cnic: cnic, otp: otp);
      final response = await _otpService.verifyOtp(request);

      // Save complete session data
      if (response.token.isNotEmpty) {
        // Save to secure storage
        await TokenStorage.saveToken(response.token);
        await AppStorage.saveUserRole(response.userTypeName);
        await AppStorage.saveUserId(response.userId);

        // Update auth session provider
        final authSession = _ref.read(authSessionProvider.notifier);
        await authSession.saveSession(
          token: response.token,
          userRole: response.userTypeName,
          userId: response.userId,
        );
      }

      state = state.copyWith(
        isLoading: false,
        verifyOtpResponse: response,
      );
      return true;
    } catch (e) {
      final errorMsg = _extractErrorMessage(e);
      state = state.copyWith(
        isLoading: false,
        error: errorMsg,
      );
      return false;
    }
  }

  // ========== HELPER METHODS ==========

  /// Clear error message
  void clearError() {
    if (state.hasError) {
      state = state.copyWith(clearError: true);
    }
  }

  /// Clear all responses (useful for navigation cleanup)
  void clearResponses() {
    state = state.copyWith(
      clearSignupResponse: true,
      clearLoginResponse: true,
    );
  }

  /// Reset entire auth state (logout)
  void resetState() {
    state = AuthState.initial();
  }

  /// Extract user-friendly error message from exception
  String _extractErrorMessage(dynamic error) {
    if (error == null) return 'An unexpected error occurred';

    if (error is ApiException) {
      return error.message;
    }

    final errorStr = error.toString();
    // Return cleaned error message for other types
    return errorStr.replaceAll('Exception:', '').trim();
  }



}
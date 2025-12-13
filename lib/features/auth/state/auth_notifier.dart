// lib/features/auth/state/auth_notifier.dart
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/donar_recipient_login_model.dart';
import '../../../data/models/donar_signup_model.dart';
import '../../../data/models/recipient_signup_model.dart';
import '../../../data/models/signup_response_model.dart';
import '../../../data/services/donar_recipient_login_service.dart';
import '../../../data/services/donar_signup_service.dart';
import '../../../data/services/recipient_signup_service.dart';

// ========== AUTH STATE ==========
class AuthState {
  final bool isLoading;
  final String? error;
  final SignupResponse? signupResponse;
  final DonorRecipientLoginResponse? loginResponse;

  const AuthState({
    this.isLoading = false,
    this.error,
    this.signupResponse,
    this.loginResponse,
  });

  factory AuthState.initial() => const AuthState();

  AuthState copyWith({
    bool? isLoading,
    String? error,
    SignupResponse? signupResponse,
    DonorRecipientLoginResponse? loginResponse,
    bool clearError = false,
    bool clearSignupResponse = false,
    bool clearLoginResponse = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      signupResponse: clearSignupResponse ? null : (signupResponse ?? this.signupResponse),
      loginResponse: clearLoginResponse ? null : (loginResponse ?? this.loginResponse),
    );
  }

  // ========== HELPER GETTERS ==========

  // Check if user has successfully signed up
  bool get hasSignedUp => signupResponse?.success ?? false;

  // Check if user has successfully logged in
  bool get hasLoggedIn => loginResponse != null;

  // Check if OTP is required after login
  bool get isOtpRequired => loginResponse?.isOtpRequired ?? false;

  // Get OTP code from login response
  String get otpCode => loginResponse?.message ?? '';

  // Get CNIC from login response
  String get loginCnic => loginResponse?.cnic ?? '';

  // Check if there's an active error
  bool get hasError => error != null && error!.isNotEmpty;
}

// ========== AUTH NOTIFIER ==========
class AuthNotifier extends StateNotifier<AuthState> {
  final DonorSignupService _donorService;
  final RecipientSignupService _recipientService;
  final DonorRecipientLoginService _loginService;

  AuthNotifier(
      this._donorService,
      this._recipientService,
      this._loginService,
      ) : super(AuthState.initial());

  // ========== LOGIN FLOW ==========

  // Login with CNIC
  // Returns true if successful, false otherwise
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
      // Extract user-friendly error message
      final errorMsg = _extractErrorMessage(e);

      state = state.copyWith(
        isLoading: false,
        error: errorMsg,
      );

      return false;
    }
  }

  // ========== SIGNUP FLOWS (EXISTING) ==========

  // Signup flow for Donor
  Future<bool> signupDonor({
    required String fullName,
    required String email,
    required String phone,
    required String cnic,
    required String sourceOfIncome,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSignupResponse: true,
    );

    try {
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
        sourceOfIncomeId: 1,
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

  // Signup flow for Recipient
  Future<bool> signupRecipient({
    required String fullName,
    required String email,
    required String phone,
    required String cnic,
    required String dob,
    required String maritalStatus,
    required File cnicFront,
    required File cnicBack,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSignupResponse: true,
    );

    try {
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

      // Mock Image Upload
      final frontUrl = await _mockUploadImage(cnicFront);
      final backUrl = await _mockUploadImage(cnicBack);

      // Map Marital Status to ID
      int maritalStatusId = _mapMaritalStatusToId(maritalStatus);

      final request = RecipientSignupRequest(
        fullName: fullName,
        cnic: formattedCnic,
        phone: formattedPhone,
        email: email,
        dateOfBirth: formattedDob,
        maritalStatusId: maritalStatusId,
        districtId: 1,
        cnicBackUrl: backUrl,
        cnicFrontUrl: frontUrl,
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

  // ========== HELPER METHODS ==========

  // Clear error message
  void clearError() {
    if (state.hasError) {
      state = state.copyWith(clearError: true);
    }
  }

  // Clear all responses (useful for navigation cleanup)
  void clearResponses() {
    state = state.copyWith(
      clearSignupResponse: true,
      clearLoginResponse: true,
    );
  }

  // Reset entire auth state (logout)
  void resetState() {
    state = AuthState.initial();
  }

  // Extract user-friendly error message from exception
  String _extractErrorMessage(dynamic error) {
    if (error == null) return 'An unexpected error occurred';

    final errorStr = error.toString();

    // Check for common patterns
    if (errorStr.contains('SocketException') || errorStr.contains('NetworkException')) {
      return 'Network error. Please check your internet connection.';
    }
    if (errorStr.contains('TimeoutException')) {
      return 'Request timeout. Please try again.';
    }
    if (errorStr.contains('FormatException')) {
      return 'Invalid data format received from server.';
    }

    // Return cleaned error message
    return errorStr.replaceAll('Exception:', '').trim();
  }

  // Map marital status string to ID
  int _mapMaritalStatusToId(String status) {
    switch (status.toLowerCase()) {
      case 'married':
        return 1;
      case 'unmarried':
        return 2;
      case 'widow':
        return 3;
      case 'divorced':
        return 4;
      default:
        return 1;
    }
  }

  // Mock image upload (replace with actual implementation)
  Future<String> _mockUploadImage(File file) async {
    // TODO: Implement actual image upload to server/cloud storage
    await Future.delayed(const Duration(milliseconds: 500));
    return "https://placehold.co/600x400.png";
  }

  @override
  void dispose() {
    _loginService.cancelRequests();
    super.dispose();
  }
}
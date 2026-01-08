// lib/data/models/signup_response_model.dart

/// Signup Response Model
/// Shared response structure for both Donor and Recipient signup
/// Used to parse API response from POST /api/register
class SignupResponse {
  final bool success;
  final String message;
  final SignupData? data;

  SignupResponse({
    required this.success,
    required this.message,
    this.data,
  });

  /// Parse JSON response from API
  factory SignupResponse.fromJson(Map<String, dynamic> json) {
    return SignupResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] != null
          ? SignupData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      if (data != null) 'data': data!.toJson(),
    };
  }

  SignupResponse copyWith({
    bool? success,
    String? message,
    SignupData? data,
  }) {
    return SignupResponse(
      success: success ?? this.success,
      message: message ?? this.message,
      data: data ?? this.data,
    );
  }

  @override
  String toString() {
    return 'SignupResponse(success: $success, message: $message, data: $data)';
  }
}

/// Nested data object containing OTP verification details
class SignupData {
  final bool isOtpRequired;
  final String cnic;
  final String message; // OTP code

  SignupData({
    required this.isOtpRequired,
    required this.cnic,
    required this.message,
  });

  factory SignupData.fromJson(Map<String, dynamic> json) {
    return SignupData(
      isOtpRequired: json['isOtpRequired'] as bool,
      cnic: json['cnic'] as String,
      message: json['message'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isOtpRequired': isOtpRequired,
      'cnic': cnic,
      'message': message,
    };
  }

  /// Get OTP code (alias for message field)
  String get otpCode => message;

  SignupData copyWith({
    bool? isOtpRequired,
    String? cnic,
    String? message,
  }) {
    return SignupData(
      isOtpRequired: isOtpRequired ?? this.isOtpRequired,
      cnic: cnic ?? this.cnic,
      message: message ?? this.message,
    );
  }

  @override
  String toString() {
    return 'SignupData(isOtpRequired: $isOtpRequired, cnic: $cnic, message: $message)';
  }
}
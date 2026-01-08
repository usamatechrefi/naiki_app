import 'package:equatable/equatable.dart';

// ========== OTP VERIFICATION REQUEST ==========

class VerifyOtpRequest extends Equatable {
  final String cnic;
  final String otp;

  const VerifyOtpRequest({
    required this.cnic,
    required this.otp,
  });

  Map<String, dynamic> toJson() {
    return {
      'cnic': cnic,
      'otp': otp,
    };
  }

  @override
  List<Object?> get props => [cnic, otp];

  /// Validation: Checks if CNIC is 13 digits and OTP is 6 digits
  bool get isValid {
    final cnicRegex = RegExp(r'^\d{13}$');
    final otpRegex = RegExp(r'^\d{6}$');
    return cnicRegex.hasMatch(cnic) && otpRegex.hasMatch(otp);
  }
}

// ========== OTP VERIFICATION RESPONSE ==========

class VerifyOtpResponse extends Equatable {
  final String token;
  final DateTime expiresAt;
  final String userId;
  final String userTypeId;
  final String userTypeName;
  final String fullName;
  final String cnic;
  final List<String> roles;

  const VerifyOtpResponse({
    required this.token,
    required this.expiresAt,
    required this.userId,
    required this.userTypeId,
    required this.userTypeName,
    required this.fullName,
    required this.cnic,
    required this.roles,
  });

  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) {
    return VerifyOtpResponse(
      token: json['token'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      userId: json['userId'] as String,
      userTypeId: json['userTypeId'] as String,
      userTypeName: json['userTypeName'] as String,
      fullName: json['fullName'] as String? ?? 'User', // Handle potential null
      cnic: json['cnic'] as String,
      roles: (json['roles'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
      'expiresAt': expiresAt.toIso8601String(),
      'userId': userId,
      'userTypeId': userTypeId,
      'userTypeName': userTypeName,
      'fullName': fullName,
      'cnic': cnic,
      'roles': roles,
    };
  }

  @override
  List<Object?> get props => [
        token,
        expiresAt,
        userId,
        userTypeId,
        userTypeName,
        fullName,
        cnic,
        roles,
      ];
}
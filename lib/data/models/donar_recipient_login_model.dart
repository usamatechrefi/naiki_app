// lib/data/models/donor_recipient_login_model.dart
// LOGIN REQUEST + RESPONSE MODELS
// Request: { "cnic": "8375620385484" }
// Response: { "isOtpRequired": true, "cnic": "8375620385484", "message": "895161" }

// ========== LOGIN REQUEST MODEL ==========
class DonorRecipientLoginRequest {
  final String cnic;

  const DonorRecipientLoginRequest({
    required this.cnic,
  });

  factory DonorRecipientLoginRequest.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      throw const FormatException('DonorRecipientLoginRequest.fromJson: json is null');
    }

    final dynamic rawCnic = json['cnic'];
    if (rawCnic == null) {
      throw const FormatException('DonorRecipientLoginRequest.fromJson: "cnic" is required');
    }

    final String cnicString = rawCnic is String ? rawCnic : rawCnic.toString();

    return DonorRecipientLoginRequest(
      cnic: cnicString.trim(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'cnic': cnic.trim(),
  };

  DonorRecipientLoginRequest copyWith({
    String? cnic,
  }) {
    return DonorRecipientLoginRequest(
      cnic: cnic ?? this.cnic,
    );
  }

  // CNIC validation: numeric only, length 13 (Pakistan CNIC format)
  bool get isValidCnic {
    final value = cnic.trim();
    final numericOnly = RegExp(r'^\d+$');
    return numericOnly.hasMatch(value) && (value.length == 13);
  }

  @override
  String toString() => 'DonorRecipientLoginRequest(cnic: $cnic)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is DonorRecipientLoginRequest &&
              runtimeType == other.runtimeType &&
              cnic == other.cnic;

  @override
  int get hashCode => cnic.hashCode;
}

// ========== LOGIN RESPONSE MODEL ==========
class DonorRecipientLoginResponse {
  final bool isOtpRequired;
  final String cnic;
  final String message; // OTP code or success message
  final String? phone; // Optional phone number from backend

  const DonorRecipientLoginResponse({
    required this.isOtpRequired,
    required this.cnic,
    required this.message,
    this.phone,
  });

  factory DonorRecipientLoginResponse.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      throw const FormatException('DonorRecipientLoginResponse.fromJson: json is null');
    }

    // Parse isOtpRequired (defensive: handle bool, string, int)
    final dynamic rawIsOtpRequired = json['isOtpRequired'];
    bool isOtpRequired = false;
    if (rawIsOtpRequired is bool) {
      isOtpRequired = rawIsOtpRequired;
    } else if (rawIsOtpRequired is String) {
      isOtpRequired = rawIsOtpRequired.toLowerCase() == 'true';
    } else if (rawIsOtpRequired is int) {
      isOtpRequired = rawIsOtpRequired == 1;
    }

    // Parse CNIC
    final dynamic rawCnic = json['cnic'];
    final String cnic = (rawCnic is String ? rawCnic : rawCnic?.toString() ?? '').trim();

    // Parse message (OTP code or message)
    final dynamic rawMessage = json['message'];
    final String message = (rawMessage is String ? rawMessage : rawMessage?.toString() ?? '').trim();

    // Parse phone (hinted phone number from backend)
    final dynamic rawPhone = json['phone'];
    final String? phone = rawPhone != null ? (rawPhone is String ? rawPhone : rawPhone.toString()).trim() : null;

    return DonorRecipientLoginResponse(
      isOtpRequired: isOtpRequired,
      cnic: cnic,
      message: message,
      phone: phone,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'isOtpRequired': isOtpRequired,
    'cnic': cnic,
    'message': message,
    if (phone != null) 'phone': phone,
  };

  DonorRecipientLoginResponse copyWith({
    bool? isOtpRequired,
    String? cnic,
    String? message,
    String? phone,
  }) {
    return DonorRecipientLoginResponse(
      isOtpRequired: isOtpRequired ?? this.isOtpRequired,
      cnic: cnic ?? this.cnic,
      message: message ?? this.message,
      phone: phone ?? this.phone,
    );
  }

  // Helper getter: Check if message contains OTP code (numeric, typically 4-6 digits)
  bool get hasOtpCode {
    final numericOnly = RegExp(r'^\d+$');
    return message.isNotEmpty && numericOnly.hasMatch(message) && message.length >= 4;
  }

  // Helper getter: Extract OTP length
  int get otpLength => message.trim().length;

  @override
  String toString() =>
      'DonorRecipientLoginResponse(isOtpRequired: $isOtpRequired, cnic: $cnic, message: $message)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is DonorRecipientLoginResponse &&
              runtimeType == other.runtimeType &&
              isOtpRequired == other.isOtpRequired &&
              cnic == other.cnic &&
              message == other.message;

  @override
  int get hashCode => Object.hash(isOtpRequired, cnic, message);
}
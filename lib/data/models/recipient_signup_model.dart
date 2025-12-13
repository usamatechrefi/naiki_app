/// Recipient Signup Request Model
/// Maps to POST /api/register request body for userType: "Recipient"
class RecipientSignupRequest {
  final String fullName;
  final String cnic;
  final String phone;
  final String userType;
  final String email;
  final String dateOfBirth; // ISO 8601 format
  final int maritalStatusId;
  final int districtId;
  final String cnicBackUrl;
  final String cnicFrontUrl;

  RecipientSignupRequest({
    required this.fullName,
    required this.cnic,
    required this.phone,
    this.userType = 'Recipient',
    required this.email,
    required this.dateOfBirth,
    required this.maritalStatusId,
    required this.districtId,
    required this.cnicBackUrl,
    required this.cnicFrontUrl,
  });

  /// Convert to JSON for API request
  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'cnic': cnic,
      'phone': phone,
      'userType': userType,
      'email': email,
      'dateOfBirth': dateOfBirth,
      'maritalStatusId': maritalStatusId,
      'districtId': districtId,
      'cnicBackUrl': cnicBackUrl,
      'cnicFrontUrl': cnicFrontUrl,
    };
  }

  /// Create from JSON (useful for testing/debugging)
  factory RecipientSignupRequest.fromJson(Map<String, dynamic> json) {
    return RecipientSignupRequest(
      fullName: json['fullName'] as String,
      cnic: json['cnic'] as String,
      phone: json['phone'] as String,
      userType: json['userType'] as String? ?? 'Recipient',
      email: json['email'] as String,
      dateOfBirth: json['dateOfBirth'] as String,
      maritalStatusId: json['maritalStatusId'] as int,
      districtId: json['districtId'] as int,
      cnicBackUrl: json['cnicBackUrl'] as String,
      cnicFrontUrl: json['cnicFrontUrl'] as String,
    );
  }

  RecipientSignupRequest copyWith({
    String? fullName,
    String? cnic,
    String? phone,
    String? userType,
    String? email,
    String? dateOfBirth,
    int? maritalStatusId,
    int? districtId,
    String? cnicBackUrl,
    String? cnicFrontUrl,
  }) {
    return RecipientSignupRequest(
      fullName: fullName ?? this.fullName,
      cnic: cnic ?? this.cnic,
      phone: phone ?? this.phone,
      userType: userType ?? this.userType,
      email: email ?? this.email,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      maritalStatusId: maritalStatusId ?? this.maritalStatusId,
      districtId: districtId ?? this.districtId,
      cnicBackUrl: cnicBackUrl ?? this.cnicBackUrl,
      cnicFrontUrl: cnicFrontUrl ?? this.cnicFrontUrl,
    );
  }

  @override
  String toString() {
    return 'RecipientSignupRequest(fullName: $fullName, cnic: $cnic, phone: $phone, userType: $userType, email: $email, dateOfBirth: $dateOfBirth, maritalStatusId: $maritalStatusId, districtId: $districtId, cnicBackUrl: $cnicBackUrl, cnicFrontUrl: $cnicFrontUrl)';
  }
}
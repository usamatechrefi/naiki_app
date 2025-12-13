// Donor Signup Request Model
// Maps to POST /api/register request body for userType: "Donor"
class DonorSignupRequest {
  final String fullName;
  final String cnic;
  final String phone;
  final String userType;
  final String email;
  final int cityId;
  final int countryId;
  final int sourceOfIncomeId;

  DonorSignupRequest({
    required this.fullName,
    required this.cnic,
    required this.phone,
    this.userType = 'Donor',
    required this.email,
    required this.cityId,
    required this.countryId,
    required this.sourceOfIncomeId,
  });

  // Convert to JSON for API request
  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'cnic': cnic,
      'phone': phone,
      'userType': userType,
      'email': email,
      'cityId': cityId,
      'countryId': countryId,
      'sourceOfIncomeId': sourceOfIncomeId,
    };
  }

  // Create from JSON (useful for testing/debugging)
  factory DonorSignupRequest.fromJson(Map<String, dynamic> json) {
    return DonorSignupRequest(
      fullName: json['fullName'] as String,
      cnic: json['cnic'] as String,
      phone: json['phone'] as String,
      userType: json['userType'] as String? ?? 'Donor',
      email: json['email'] as String,
      cityId: json['cityId'] as int,
      countryId: json['countryId'] as int,
      sourceOfIncomeId: json['sourceOfIncomeId'] as int,
    );
  }

  DonorSignupRequest copyWith({
    String? fullName,
    String? cnic,
    String? phone,
    String? userType,
    String? email,
    int? cityId,
    int? countryId,
    int? sourceOfIncomeId,
  }) {
    return DonorSignupRequest(
      fullName: fullName ?? this.fullName,
      cnic: cnic ?? this.cnic,
      phone: phone ?? this.phone,
      userType: userType ?? this.userType,
      email: email ?? this.email,
      cityId: cityId ?? this.cityId,
      countryId: countryId ?? this.countryId,
      sourceOfIncomeId: sourceOfIncomeId ?? this.sourceOfIncomeId,
    );
  }

  @override
  String toString() {
    return 'DonorSignupRequest(fullName: $fullName, cnic: $cnic, phone: $phone, userType: $userType, email: $email, cityId: $cityId, countryId: $countryId, sourceOfIncomeId: $sourceOfIncomeId)';
  }
}
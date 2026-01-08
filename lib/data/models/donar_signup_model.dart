import 'dart:io';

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
  final File cnicBack;
  final File cnicFront;
  final File selfie;

  // Document Type IDs (fetched from API)
  final int selfieTypeId;
  final int cnicFrontTypeId;
  final int cnicBackTypeId;

  DonorSignupRequest({
    required this.fullName,
    required this.cnic,
    required this.phone,
    this.userType = 'Donor',
    required this.email,
    required this.cityId,
    required this.countryId,
    required this.sourceOfIncomeId,
    required this.cnicBack,
    required this.cnicFront,
    required this.selfie,
    required this.selfieTypeId,
    required this.cnicFrontTypeId,
    required this.cnicBackTypeId,
  });

  // Convert to JSON - Not used for Multipart, but kept for logging/debug (files excluded/stringified)
  Map<String, String> toMap() {
    return {
      'fullName': fullName,
      'cnic': cnic,
      'phone': phone,
      'userType': userType,
      'email': email,
      'cityId': cityId.toString(),
      'countryId': countryId.toString(),
      'sourceOfIncomeId': sourceOfIncomeId.toString(),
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
      // Files are not part of fromJson, so dummy values are used or they should be nullable
      cnicBack: File(''),
      cnicFront: File(''),
      selfie: File(''),
      selfieTypeId: 0, // Dummy value
      cnicFrontTypeId: 0, // Dummy value
      cnicBackTypeId: 0, // Dummy value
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
    File? cnicBack,
    File? cnicFront,
    File? selfie,
    int? selfieTypeId,
    int? cnicFrontTypeId,
    int? cnicBackTypeId,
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
      cnicBack: cnicBack ?? this.cnicBack,
      cnicFront: cnicFront ?? this.cnicFront,
      selfie: selfie ?? this.selfie,
      selfieTypeId: selfieTypeId ?? this.selfieTypeId,
      cnicFrontTypeId: cnicFrontTypeId ?? this.cnicFrontTypeId,
      cnicBackTypeId: cnicBackTypeId ?? this.cnicBackTypeId,
    );
  }

  @override
  String toString() {
    return 'DonorSignupRequest(fullName: $fullName, cnic: $cnic, phone: $phone, userType: $userType, email: $email, cityId: $cityId, countryId: $countryId, sourceOfIncomeId: $sourceOfIncomeId, cnicBack: ${cnicBack.path}, cnicFront: ${cnicFront.path}, selfie: ${selfie.path})';
  }
}
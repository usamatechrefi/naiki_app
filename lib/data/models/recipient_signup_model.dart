import 'dart:io';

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
  final File cnicBack;
  final File cnicFront;
  final File selfie;
  
  // Document Type IDs (fetched from API)
  final int selfieTypeId;
  final int cnicFrontTypeId;
  final int cnicBackTypeId;

  RecipientSignupRequest({
    required this.fullName,
    required this.cnic,
    required this.phone,
    this.userType = 'Recipient',
    required this.email,
    required this.dateOfBirth,
    required this.maritalStatusId,
    required this.districtId,
    required this.cnicBack,
    required this.cnicFront,
    required this.selfie,
    required this.selfieTypeId,
    required this.cnicFrontTypeId,
    required this.cnicBackTypeId,
  });

  /// Convert to JSON - Not used for Multipart, but kept for logging/debug (files excluded/stringified)
  Map<String, String> toMap() {
    return {
      'fullName': fullName,
      'cnic': cnic,
      'phone': phone,
      'userType': userType,
      'email': email,
      'dateOfBirth': dateOfBirth,
      'maritalStatusId': maritalStatusId.toString(),
      'districtId': districtId.toString(),
    };
  }

  @override
  String toString() {
    return 'RecipientSignupRequest(fullName: $fullName, cnic: $cnic, phone: $phone, userType: $userType, email: $email, dateOfBirth: $dateOfBirth, maritalStatusId: $maritalStatusId, districtId: $districtId, cnicBack: ${cnicBack.path}, cnicFront: ${cnicFront.path}, selfie: ${selfie.path})';
  }
}

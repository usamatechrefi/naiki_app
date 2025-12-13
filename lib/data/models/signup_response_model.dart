// Signup Response Model
// Shared response structure for both Donor and Recipient signup
// Used to parse API response from POST /api/register
class SignupResponse {
  final bool success;
  final String message;
  final SignupData? data;

  SignupResponse({
    required this.success,
    required this.message,
    this.data,
  });

  // Parse JSON response from API
  factory SignupResponse.fromJson(Map<String, dynamic> json) {
    return SignupResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] != null
          ? SignupData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  // Convert to JSON (useful for caching/testing)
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

// Nested data object containing userId
class SignupData {
  final String userId;

  SignupData({required this.userId});

  factory SignupData.fromJson(Map<String, dynamic> json) {
    return SignupData(
      userId: json['userId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
    };
  }

  SignupData copyWith({String? userId}) {
    return SignupData(userId: userId ?? this.userId);
  }

  @override
  String toString() => 'SignupData(userId: $userId)';
}
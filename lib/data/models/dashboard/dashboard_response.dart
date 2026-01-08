
import 'package:equatable/equatable.dart';

class DashboardResponse extends Equatable {
  final bool success;
  final DashboardData? data;
  final String? message;

  const DashboardResponse({
    required this.success,
    this.data,
    this.message,
  });

  factory DashboardResponse.fromJson(Map<String, dynamic> json) {
    return DashboardResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: json['data'] != null ? DashboardData.fromJson(json['data']) : null,
    );
  }

  @override
  List<Object?> get props => [success, data, message];
}

class DashboardData extends Equatable {
  final ProfileData profile;
  final StatsData stats;
  final List<ActiveRequestData> activeRequests;

  const DashboardData({
    required this.profile,
    required this.stats,
    required this.activeRequests,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      profile: ProfileData.fromJson(json['profile'] ?? {}),
      stats: StatsData.fromJson(json['stats'] ?? {}),
      activeRequests: (json['activeRequests'] as List<dynamic>?)
              ?.map((e) => ActiveRequestData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  @override
  List<Object?> get props => [profile, stats, activeRequests];
}

class ProfileData extends Equatable {
  final String fullName;

  const ProfileData({required this.fullName});

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    return ProfileData(
      fullName: json['fullName'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [fullName];
}

class StatsData extends Equatable {
  final int totalReceived;
  final String currency;
  final int activeRequests;

  const StatsData({
    required this.totalReceived,
    required this.currency,
    required this.activeRequests,
  });

  factory StatsData.fromJson(Map<String, dynamic> json) {
    return StatsData(
      totalReceived: (json['totalReceived'] as num?)?.toInt() ?? 0,
      currency: json['currency'] as String? ?? 'PKR',
      activeRequests: json['activeRequests'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props => [totalReceived, currency, activeRequests];
}

class ActiveRequestData extends Equatable {
  final String requestId;
  final String status;
  final int targetAmount;
  final int receivedAmount;
  final double progressPercent;
  final String? requestType;

  const ActiveRequestData({
    required this.requestId,
    required this.status,
    required this.targetAmount,
    required this.receivedAmount,
    required this.progressPercent,
    this.requestType,
  });

  factory ActiveRequestData.fromJson(Map<String, dynamic> json) {
    return ActiveRequestData(
      requestId: json['requestId'] as String? ?? '',
      status: json['status'] as String? ?? 'Pending',
      targetAmount: (json['targetAmount'] as num?)?.toInt() ?? 0,
      receivedAmount: (json['receivedAmount'] as num?)?.toInt() ?? 0,
      progressPercent: (json['progressPercent'] as num?)?.toDouble() ?? 0.0,
      requestType: json['requestType'] as String?,
    );
  }

  @override
  List<Object?> get props => [
        requestId,
        status,
        targetAmount,
        receivedAmount,
        progressPercent,
        requestType,
      ];
}


import 'package:equatable/equatable.dart';

class DonorDashboardResponse extends Equatable {
  final bool success;
  final String? message;
  final DonorDashboardData? data;

  const DonorDashboardResponse({
    required this.success,
    this.message,
    this.data,
  });

  factory DonorDashboardResponse.fromJson(Map<String, dynamic> json) {
    return DonorDashboardResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: json['data'] != null ? DonorDashboardData.fromJson(json['data']) : null,
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

class DonorDashboardData extends Equatable {
  final String currency;
  final int totalDonations;
  final int womenHelped;
  final int thisMonthDonations;

  const DonorDashboardData({
    required this.currency,
    required this.totalDonations,
    required this.womenHelped,
    required this.thisMonthDonations,
  });

  factory DonorDashboardData.fromJson(Map<String, dynamic> json) {
    return DonorDashboardData(
      currency: json['currency'] as String? ?? 'PKR',
      totalDonations: (json['totalDonations'] as num?)?.toInt() ?? 0,
      womenHelped: (json['womenHelped'] as num?)?.toInt() ?? 0,
      thisMonthDonations: (json['thisMonthDonations'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [currency, totalDonations, womenHelped, thisMonthDonations];
}

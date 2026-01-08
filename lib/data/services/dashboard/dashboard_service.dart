
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/http_client.dart';
import '../../models/dashboard/dashboard_response.dart';
import '../../models/dashboard/donor_dashboard_response.dart';

final dashboardServiceProvider = Provider<DashboardService>((ref) {
  return DashboardService();
});

class DashboardService {
  final HttpClient _http = HttpClient();

  Future<DashboardResponse> fetchDashboard() async {
    try {
      final responseData = await _http.get(ApiEndpoints.dashboard, requiresAuth: true);
      return DashboardResponse.fromJson(responseData);
    } catch (e) {
      rethrow;
    }
  }

  Future<DonorDashboardResponse> fetchDonorDashboard() async {
    try {
      final responseData = await _http.get(ApiEndpoints.donorDashboard, requiresAuth: true);
      return DonorDashboardResponse.fromJson(responseData);
    } catch (e) {
      rethrow;
    }
  }
}

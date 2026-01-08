
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/dashboard/donor_dashboard_response.dart';
import '../../../data/services/dashboard/dashboard_service.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../auth/state/auth_session_provider.dart';

class DonorDashboardState {
  final bool isLoading;
  final DonorDashboardData? data;
  final String? error;

  const DonorDashboardState({
    this.isLoading = false,
    this.data,
    this.error,
  });

  DonorDashboardState copyWith({
    bool? isLoading,
    DonorDashboardData? data,
    String? error,
  }) {
    return DonorDashboardState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
      error: error,
    );
  }
}

class DonorDashboardNotifier extends StateNotifier<DonorDashboardState> {
  final DashboardService _service;
  final Ref _ref;

  DonorDashboardNotifier(this._service, this._ref) : super(const DonorDashboardState()) {
    fetchDashboard();
  }

  Future<void> fetchDashboard() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _service.fetchDonorDashboard();
      if (response.success) {
        state = state.copyWith(isLoading: false, data: response.data);
      } else {
        state = state.copyWith(isLoading: false, error: response.message ?? 'Failed to fetch donor dashboard');
      }
    } on UnauthorizedException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      _ref.read(authSessionProvider.notifier).logout();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final donorDashboardProvider = StateNotifierProvider.autoDispose<DonorDashboardNotifier, DonorDashboardState>((ref) {
  final service = ref.read(dashboardServiceProvider);
  return DonorDashboardNotifier(service, ref);
});

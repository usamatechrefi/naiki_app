
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/dashboard/dashboard_response.dart';
import '../../../data/services/dashboard/dashboard_service.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../auth/state/auth_session_provider.dart';

class DashboardState {
  final bool isLoading;
  final DashboardData? data;
  final String? error;

  const DashboardState({
    this.isLoading = false,
    this.data,
    this.error,
  });

  DashboardState copyWith({
    bool? isLoading,
    DashboardData? data,
    String? error,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
      error: error,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  final DashboardService _service;
  final Ref _ref;

  DashboardNotifier(this._service, this._ref) : super(const DashboardState()) {
    fetchDashboard();
  }

  Future<void> fetchDashboard() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _service.fetchDashboard();
      if (response.success) {
        state = state.copyWith(isLoading: false, data: response.data);
      } else {
        state = state.copyWith(isLoading: false, error: response.message ?? 'Failed to fetch dashboard');
      }
    } on UnauthorizedException catch (e) {
      // Auto-logout on unauthorized session
      state = state.copyWith(isLoading: false, error: e.message);
      _ref.read(authSessionProvider.notifier).logout();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final dashboardProvider = StateNotifierProvider.autoDispose<DashboardNotifier, DashboardState>((ref) {
  // LOOSE COUPLING: Service instance is injected by Riverpod, decoupling implementation details from state management.
  final service = ref.read(dashboardServiceProvider);
  return DashboardNotifier(service, ref);
});

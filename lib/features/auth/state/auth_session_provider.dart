import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/platform/app_storage.dart';
import 'auth_providers.dart';
import '../../recipient/state/dashboard_provider.dart';
import '../../donor/state/donor_dashboard_provider.dart';

/// Authentication state model
class AuthSessionState {
  final bool isLoggedIn;
  final String? userRole; // 'Donor' or 'Recipient'
  final String? userId;
  final String? token;
  final bool isLoading;

  const AuthSessionState({
    this.isLoggedIn = false,
    this.userRole,
    this.userId,
    this.token,
    this.isLoading = true,
  });

  AuthSessionState copyWith({
    bool? isLoggedIn,
    String? userRole,
    String? userId,
    String? token,
    bool? isLoading,
  }) {
    return AuthSessionState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      userRole: userRole ?? this.userRole,
      userId: userId ?? this.userId,
      token: token ?? this.token,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  bool get isDonor => userRole?.toLowerCase() == 'donor';
  bool get isRecipient => userRole?.toLowerCase() == 'recipient';
}

/// Auth session notifier
class AuthSessionNotifier extends StateNotifier<AuthSessionState> {
  final Ref _ref;

  AuthSessionNotifier(this._ref) : super(const AuthSessionState()) {
    _loadSession();
  }

  /// Load session from storage on app start
  Future<void> _loadSession() async {
    state = state.copyWith(isLoading: true);

    try {
      final session = await AppStorage.getUserSession();
      final token = session['token'];
      final role = session['role'];
      final userId = session['userId'];

      state = AuthSessionState(
        isLoggedIn: token != null && token.isNotEmpty,
        userRole: role,
        userId: userId,
        token: token,
        isLoading: false,
      );
    } catch (e) {
      state = const AuthSessionState(isLoading: false);
    }
  }

  /// Save user session after successful login/signup
  Future<void> saveSession({
    required String token,
    required String userRole,
    String? userId,
  }) async {
    await AppStorage.saveToken(token);
    await AppStorage.saveUserRole(userRole);
    if (userId != null) {
      await AppStorage.saveUserId(userId);
    }

    state = AuthSessionState(
      isLoggedIn: true,
      userRole: userRole,
      userId: userId,
      token: token,
      isLoading: false,
    );
  }

  /// Logout and clear session
  Future<void> logout() async {
    // 1. Clear physical storage
    await AppStorage.clearUserSession();

    // 2. Invalidate user-specific providers to prevent data leakage between users
    // This is the root cause fix: ensuring providers are reset when user changes
    _ref.invalidate(authNotifierProvider);
    _ref.invalidate(dashboardProvider);
    _ref.invalidate(donorDashboardProvider);

    state = const AuthSessionState(isLoggedIn: false, isLoading: false);
  }

  /// Refresh session (useful after app resume)
  Future<void> refreshSession() async {
    await _loadSession();
  }
}

/// Provider for auth session
final authSessionProvider = StateNotifierProvider<AuthSessionNotifier, AuthSessionState>((ref) {
  return AuthSessionNotifier(ref);
});

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/app_routes.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../../core/platform/app_storage.dart';
import '../../../../data/models/dashboard/dashboard_response.dart';
import '../../../../shared/widgets/common/confirmation_dialog.dart';
import '../../../../shared/widgets/common/fixed_bottom_button.dart';
import '../../../auth/state/auth_session_provider.dart';
import '../../state/dashboard_provider.dart';
import '../widgets/dashboard_widgets/activity_item_widget.dart';
import '../widgets/dashboard_widgets/request_card_widget.dart';
import '../widgets/dashboard_widgets/stats_card_widget.dart';
import '../../../../shared/widgets/common/error_state_widget.dart';

// ROLE: UI (Smart Widget)
// RESPONSIBILITY: Displays the main recipient dashboard.
// LOGIC: Should strictly only READ state from providers and Dispatch events. No heavy business logic here.
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}
class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  // Toggle state for expanding/collapsing the active requests list
  bool _isRequestsExpanded = false;

  @override
  void initState() {
    super.initState();
    // Initial fetch happens in the provider, but we can call it here if needed
  }

  // UI HELPER: Handles Pull-to-Refresh
  Future<void> _handleRefresh() async {
    // TRIGGER: Call notifier method to reload data
    await ref.read(dashboardProvider.notifier).fetchDashboard();
  }

  Future<void> _handleLogout() async {
    final confirmed = await showConfirmationDialog(
      context,
      title: 'Logout',
      message: 'Are you sure you want to logout?',
      confirmText: 'Logout',
      isDestructive: true,
    );

    if (confirmed == true) {
      await AppStorage.clearUserSession();
      final authSession = ref.read(authSessionProvider.notifier);
      await authSession.logout();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.welcome,
          (route) => false,
        );
      }
    }
  }

  void _handleNotification() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notifications coming soon!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen for auth state changes (e.g. auto-logout)
    ref.listen<AuthSessionState>(authSessionProvider, (previous, next) {
      if (!next.isLoggedIn) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.welcome,
          (route) => false,
        );
      }
    });

    // PATTERN: Watch the provider to rebuild on state changes
    final dashboardState = ref.watch(dashboardProvider);
    final stats = dashboardState.data?.stats;
    final profile = dashboardState.data?.profile;
    final activeRequests = dashboardState.data?.activeRequests ?? [];

    return Scaffold(
      backgroundColor: AppColors.backgroundLightOliveLighter,
      body: Stack(
        children: [
          Column(
            children: [
              _buildFixedTopSection(profile?.fullName ?? 'User'),
              Expanded(
                child: dashboardState.isLoading && dashboardState.data == null
                    ? const Center(child: CircularProgressIndicator(color: AppColors.backgroundDarkLeaf))
                    : dashboardState.error != null && dashboardState.data == null
                        ? ErrorStateWidget(
                            error: dashboardState.error!,
                            onRetry: _handleRefresh,
                          )
                        : RefreshIndicator(
                            onRefresh: _handleRefresh,
                            color: AppColors.backgroundDarkLeaf,
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 90),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: AppDimensions.marginLG),
                                    _buildStatsSection(stats),
                                    const SizedBox(height: AppDimensions.marginXL),
                                    _buildActiveRequestsSection(activeRequests),
                                    const SizedBox(height: AppDimensions.marginXL),
                                    _buildRecentActivitySection(), 
                                    const SizedBox(height: AppDimensions.marginXL),
                                  ],
                                ),
                              ),
                            ),
                          ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FixedBottomButton(
              text: 'Create New Request',
              icon: Icons.add,
              onPressed: () {
                Navigator.of(context).pushNamed('/recipient/create-request');
              },
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildFixedTopSection(String fullName) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundDarkLeaf,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowSoft,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingLG,
                vertical: 12,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Dashboard',
                    style: AppTextStyles.headlineMedium.copyWith(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout_rounded, color: Colors.white, size: 26),
                    onPressed: _handleLogout,
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.paddingLG,
                AppDimensions.paddingMD,
                AppDimensions.paddingLG,
                AppDimensions.paddingLG,
              ),
              decoration: const BoxDecoration(
                color: AppColors.backgroundLightOliveLightest,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.backgroundDarkLeaf,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.shadowMedium,
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.person_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                fullName,
                                style: AppTextStyles.titleLarge.copyWith(
                                  color: AppColors.textBlack,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.notifications_outlined, color: AppColors.backgroundDarkLeaf, size: 22),
                              onPressed: _handleNotification,
                              padding: const EdgeInsets.all(8),
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection(StatsData? stats) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingLG),
      child: Row(
        children: [
          Expanded(
            child: StatsCardWidget(
              icon: Icons.fmd_good_sharp, // Replaced generic heart for something cleaner
              label: 'Total Received',
              value: stats != null ? stats.totalReceived.toString() : '0',
              currency: stats?.currency ?? 'PKR',
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: StatsCardWidget(
              icon: Icons.trending_up,
              label: 'Active Requests',
              value: stats != null ? stats.activeRequests.toString() : '0',
              currency: null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveRequestsSection(List<ActiveRequestData> requests) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingLG),
          child: Text(
            'Active Requests',
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.textBlack,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.marginMD),
        if (requests.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingLG),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.backgroundDarkLeaf.withAlpha(26)), // 0.1 opacity
              ),
              child: Column(
                children: [
                  Icon(Icons.assignment_outlined, size: 48, color: AppColors.textSecondary.withAlpha(128)), // 0.5 opacity
                  const SizedBox(height: 12),
                  Text(
                    'No active requests found.',
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingLG),
            child: Column(
              children: [
                // Display limited items (first 2) or all items based on expansion state
                ...(_isRequestsExpanded ? requests : requests.take(2)).map((request) {
                  // Safe ID display
                  final displayId = request.requestId.length >= 8 
                      ? request.requestId.substring(0, 8).toUpperCase()
                      : request.requestId.toUpperCase();
                      
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppDimensions.marginMD),
                    child: RequestCardWidget(
                      title: request.requestType ?? 'Charity Request',
                      createdDate: 'ID: $displayId',
                      status: request.status,
                      statusColor: _getStatusColor(request.status),
                      progress: (request.progressPercent / 100).clamp(0.0, 1.0),
                      currentAmount: request.receivedAmount,
                      targetAmount: request.targetAmount,
                    ),
                  );
                }),
                
                // Show "See More" / "See Less" only if there are more than 2 requests
                if (requests.length > 2)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Center(
                      child: TextButton(
                        onPressed: () {
                          setState(() {
                            _isRequestsExpanded = !_isRequestsExpanded;
                          });
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.backgroundDarkLeaf,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _isRequestsExpanded ? 'See Less' : 'See More',
                              style: AppTextStyles.labelLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.backgroundDarkLeaf,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              _isRequestsExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return AppColors.successLight;
      case 'pending':
        return AppColors.warningLight;
      case 'rejected':
        return AppColors.errorLight;
      default:
        return AppColors.neutralLight;
    }
  }

  Widget _buildRecentActivitySection() {
    // Keeping this as placeholder for now as per requirement to modify existing components
    // In a real app, this would also be dynamic from an API
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingLG),
          child: Text(
            'Recent Activity',
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.textBlack,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.marginMD),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingLG),
          child: Column(
            children: [
              ActivityItemWidget(
                title: 'No recent activities',
                time: '-',
                amount: '',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

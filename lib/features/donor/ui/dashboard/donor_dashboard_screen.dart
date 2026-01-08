import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../../data/models/dashboard/donor_dashboard_response.dart';
import '../../../../shared/widgets/common/dashboard_app_bar.dart';
import '../../../../shared/widgets/common/error_state_widget.dart';
import '../widgets/dashboard_widgets/donor_stats_card.dart';
import '../widgets/dashboard_widgets/recipient_card_widget.dart';
import '../widgets/custom_donor_bottom_nav_bar.dart';
import '../donation/donation_amount_screen.dart';
import '../../../../core/config/app_routes.dart';
import '../../../auth/state/auth_session_provider.dart';
import '../../state/donor_dashboard_provider.dart';
import '../../state/my_donations_provider.dart';
import '../../../../data/models/donor/browse_requests_model.dart';

// ROLE: UI (Smart Widget)
// RESPONSIBILITY: Displays the main donor dashboard with stats and actions.
// LOGIC: Delegates all data fetching and state management to DonorDashboardNotifier.
class DonorDashboardScreen extends ConsumerStatefulWidget {
  const DonorDashboardScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<DonorDashboardScreen> createState() => _DonorDashboardScreenState();
}

class _DonorDashboardScreenState extends ConsumerState<DonorDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    // PATTERN: Listen to auth session for auto-logout or other side effects
    ref.listen<AuthSessionState>(authSessionProvider, (previous, next) {
      if (!next.isLoggedIn) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.welcome,
          (route) => false,
        );
      }
    });


    // PATTERN: Watch local provider state
    final donorDashboardState = ref.watch(donorDashboardProvider);
    final stats = donorDashboardState.data;

    return Scaffold(
      backgroundColor: AppColors.backgroundLightOliveLighter,
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            ref.read(donorDashboardProvider.notifier).fetchDashboard(),
            ref.read(myDonationsProvider.notifier).fetchMyDonations(),
          ]);
        },
        color: AppColors.backgroundDarkLeaf,
        child: Column(
          children: [
            // Fixed Top Section (AppBar + Donor Stats)
            _buildFixedTopSection(stats, donorDashboardState.isLoading),

            // Scrollable Content
            Expanded(
              child: donorDashboardState.isLoading && stats == null
                  ? const Center(child: CircularProgressIndicator(color: AppColors.backgroundDarkLeaf))
                  : donorDashboardState.error != null && stats == null
                      ? ErrorStateWidget(
                          error: donorDashboardState.error!,
                          title: 'Failed to load dashboard',
                          retryText: 'Retry',
                          onRetry: () => ref.read(donorDashboardProvider.notifier).fetchDashboard(),
                        )
                      : SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: AppDimensions.marginLG),

                              // Women In Need Section
                              _buildWomenInNeedSection(),

                              const SizedBox(height: AppDimensions.marginXL),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomDonorBottomNavBar(
        currentIndex: 0,
        onTap: (index) {
          // Navigation is handled inside the widget
        },
      ),
    );
  }

  Widget _buildFixedTopSection(DonorDashboardData? stats, bool isLoading) {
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
            // AppBar
            const DashboardAppBar(),

            // Give Charity Section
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Give Charity Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Give Charity',
                        style: AppTextStyles.titleLarge.copyWith(
                          color: AppColors.textBlack,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (isLoading)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.backgroundDarkLeaf,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.marginMD),

                  // Stats Row
                  Row(
                    children: [
                      Expanded(
                        child: DonorStatsCard(
                          label: 'Your Total Donations',
                          value: stats?.totalDonations.toString() ?? '0',
                          currency: stats?.currency ?? 'PKR',
                          icon: Icons.favorite,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppDimensions.marginMD),

                  // Secondary Stats
                  Row(
                    children: [
                      Expanded(
                        child: DonorStatsCard(
                          label: 'Women Helped',
                          value: stats?.womenHelped.toString() ?? '0',
                          currency: null,
                          icon: Icons.people,
                          isSmall: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DonorStatsCard(
                          label: 'This Month',
                          value: stats?.thisMonthDonations.toString() ?? '0',
                          currency: stats?.currency ?? 'PKR',
                          icon: Icons.calendar_today,
                          isSmall: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildWomenInNeedSection() {
    final myDonationsState = ref.watch(myDonationsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingLG,
          ),
          child: Text(
            'Women In Need',
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.textBlack,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.marginMD),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingLG,
          ),
          child: myDonationsState.isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.backgroundDarkLeaf))
              : myDonationsState.error != null
                  ? Center(child: Text(myDonationsState.error!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.error)))
                  : myDonationsState.items.isEmpty
                      ? _buildEmptyRequestsState()
                      : Column(
                          children: myDonationsState.items.map((request) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppDimensions.marginMD,
                              ),
                                child: RecipientCardWidget(
                                  name: request.userFullName,
                                  requestTitle: request.story,
                                  progress: 0.0,
                                  currentAmount: 0,
                                  targetAmount: request.targetAmount.toInt(),
                                  bankName: request.bankAccounts?.bankName,
                                  accountNumber: request.bankAccounts?.accountNumber,
                                  onDonatePressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => DonationAmountScreen(
                                          requestId: request.id,
                                          recipientName: request.userFullName,
                                          requestTitle: request.story,
                                          targetAmount: request.targetAmount.toInt(),
                                          currentAmount: 0,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                            );
                          }).toList(),
                        ),
        ),
      ],
    );
  }

  Widget _buildEmptyRequestsState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.paddingLG),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.backgroundDarkLeaf.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Icon(Icons.volunteer_activism_outlined, size: 48, color: AppColors.backgroundDarkLeaf.withOpacity(0.5)),
          const SizedBox(height: 12),
          Text(
            'No requests assigned yet',
            style: AppTextStyles.titleMedium.copyWith(color: AppColors.textBlack),
          ),
          const SizedBox(height: 8),
          Text(
            'Go to Browse to find women in need and assign them to yourself.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/constants/text_styles.dart';
import '../widgets/dashboard_widgets/recipient_card_widget.dart';
import '../widgets/custom_donor_bottom_nav_bar.dart';
import 'browse_widgets/category_chip_widget.dart';
import 'browse_widgets/search_bar_header.dart';
import '../donation/donation_amount_screen.dart';
import '../../state/browse_notifier.dart';
import '../../../../data/models/donor/browse_requests_model.dart';
import '../../../common/state/request_types_provider.dart';

class BrowseWomenScreen extends ConsumerStatefulWidget {
  const BrowseWomenScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<BrowseWomenScreen> createState() => _BrowseWomenScreenState();
}

class _BrowseWomenScreenState extends ConsumerState<BrowseWomenScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      ref.read(browseNotifierProvider.notifier).setSearchQuery(_searchController.text);
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        ref.read(browseNotifierProvider.notifier).loadMore();
      }
    });

    // Fetch dynamic categories on init
    Future.microtask(() => ref.read(requestTypesProvider.notifier).fetchRequestTypes());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final browseState = ref.watch(browseNotifierProvider);
    final requestTypesState = ref.watch(requestTypesProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLightOliveLighter,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundDarkLeaf,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'Browse women',
          style: AppTextStyles.headlineMedium.copyWith(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: AppDimensions.paddingMD),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(
                Icons.notifications_outlined,
                color: Colors.white,
                size: 26,
              ),
              onPressed: () {
                // TODO: Navigate to notifications
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar Header
          SearchBarHeader(
            controller: _searchController,
            onChanged: (value) {
              // Notifier's search logic is handled via controller listener
            },
          ),

          // Dynamic Categories Section
          Container(
            color: AppColors.backgroundDarkLeaf,
            padding: const EdgeInsets.only(
              bottom: AppDimensions.paddingMD,
            ),
            child: SizedBox(
              height: 42,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingLG,
                ),
                itemCount: requestTypesState.items.length + 1, // +1 for "All"
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: CategoryChipWidget(
                        label: 'All',
                        isSelected: browseState.requestTypeId == null,
                        onTap: () {
                          ref.read(browseNotifierProvider.notifier).setRequestType(null);
                        },
                      ),
                    );
                  }

                  final category = requestTypesState.items[index - 1];
                  return Padding(
                    padding: EdgeInsets.only(
                      right: index < requestTypesState.items.length ? 10 : 0,
                    ),
                    child: CategoryChipWidget(
                      label: category.label,
                      isSelected: browseState.requestTypeId == category.id,
                      onTap: () {
                        ref.read(browseNotifierProvider.notifier).setRequestType(category.id);
                      },
                    ),
                  );
                },
              ),
            ),
          ),

          // Women List Section
          Expanded(
            child: browseState.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.backgroundDarkLeaf))
                : browseState.error != null
                    ? _buildErrorState(browseState.error!)
                    : browseState.items.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            onRefresh: () => ref.read(browseNotifierProvider.notifier).fetchRequests(isRefresh: true),
                            color: AppColors.backgroundDarkLeaf,
                            child: ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.all(AppDimensions.paddingLG),
                              itemCount: browseState.items.length + (browseState.isLoadMoreLoading ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index == browseState.items.length) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 20),
                                    child: Center(child: CircularProgressIndicator(color: AppColors.backgroundDarkLeaf)),
                                  );
                                }

                                final request = browseState.items[index];
                                return Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppDimensions.marginMD,
                                  ),
                                    child: RecipientCardWidget(
                                      name: request.userFullName,
                                      requestTitle: request.story,
                                      progress: 0.0, // API doesn't return progress details yet
                                      currentAmount: 0,
                                      targetAmount: request.targetAmount.toInt(),
                                    bankName: request.bankAccounts?.bankName,
                                    accountNumber: request.bankAccounts?.accountNumber,
                                    buttonText: 'Assign to Me',
                                    isLoading: browseState.assigningId == request.id, // Handle loading state
                                    onDonatePressed: () {
                                      ref.read(browseNotifierProvider.notifier).assignRequest(
                                        request.id,
                                        onSuccess: (message) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text(message), backgroundColor: AppColors.success),
                                          );
                                        },
                                        onError: (error) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text(error), backgroundColor: AppColors.error),
                                          );
                                        },
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      bottomNavigationBar: CustomDonorBottomNavBar(
        currentIndex: 1, // Browse tab
        onTap: (index) {
          // Navigation handled inside widget
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 64,
            color: AppColors.textSecondary.withOpacity(0.3),
          ),
          const SizedBox(height: AppDimensions.marginMD),
          Text(
            'No donation requests found',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingLG),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              'Failed to load requests',
              style: AppTextStyles.titleMedium.copyWith(color: AppColors.textBlack),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => ref.read(browseNotifierProvider.notifier).fetchRequests(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.backgroundDarkLeaf,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
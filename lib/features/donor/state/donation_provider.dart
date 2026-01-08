
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/services/donor/browse_service.dart';
import 'my_donations_provider.dart';

class DonationState {
  final bool isLoading;
  final String? error;
  final bool success;

  const DonationState({
    this.isLoading = false,
    this.error,
    this.success = false,
  });

  DonationState copyWith({
    bool? isLoading,
    String? error,
    bool? success,
  }) {
    return DonationState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      success: success ?? this.success,
    );
  }
}

class DonationNotifier extends StateNotifier<DonationState> {
  final BrowseRequestsService _service;
  final Ref _ref;

  DonationNotifier(this._service, this._ref) : super(const DonationState());

  Future<void> submitDonation({
    required String requestId,
    required double amount,
    required int donationTypeId,
    required File donationDocument,
  }) async {
    state = state.copyWith(isLoading: true, error: null, success: false);
    
    try {
      final success = await _service.donateNow(
        requestId: requestId,
        amount: amount,
        donationTypeId: donationTypeId,
        donationDocument: donationDocument,
      );
      
      if (success) {
        state = state.copyWith(isLoading: false, success: true);
        // Refresh my donations list to reflect changes
        _ref.invalidate(myDonationsProvider);
      } else {
        state = state.copyWith(isLoading: false, error: 'Donation failed. Please try again.');
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = const DonationState();
  }
}

final donationProvider = StateNotifierProvider.autoDispose<DonationNotifier, DonationState>((ref) {
  final service = ref.read(browseRequestsServiceProvider);
  return DonationNotifier(service, ref);
});

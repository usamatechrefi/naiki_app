
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/donor/browse_requests_model.dart';
import '../../../data/services/donor/browse_service.dart';

class MyDonationsState {
  final bool isLoading;
  final List<DonationRequest> items;
  final String? error;

  const MyDonationsState({
    this.isLoading = false,
    this.items = const [],
    this.error,
  });

  MyDonationsState copyWith({
    bool? isLoading,
    List<DonationRequest>? items,
    String? error,
  }) {
    return MyDonationsState(
      isLoading: isLoading ?? this.isLoading,
      items: items ?? this.items,
      error: error,
    );
  }
}

class MyDonationsNotifier extends StateNotifier<MyDonationsState> {
  final BrowseRequestsService _service;

  MyDonationsNotifier(this._service) : super(const MyDonationsState()) {
    fetchMyDonations();
  }

  Future<void> fetchMyDonations() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final items = await _service.fetchMyDonations();
      state = state.copyWith(isLoading: false, items: items);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final myDonationsProvider = StateNotifierProvider.autoDispose<MyDonationsNotifier, MyDonationsState>((ref) {
  final service = ref.read(browseRequestsServiceProvider);
  return MyDonationsNotifier(service);
});

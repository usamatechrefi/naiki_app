
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/donor/browse_requests_model.dart';
import '../../../data/services/donor/browse_service.dart';
import 'my_donations_provider.dart';

class BrowseState {
  final bool isLoading;
  final bool isLoadMoreLoading;
  final List<DonationRequest> items;
  final String? error;
  final String searchQuery;
  final int? requestTypeId;
  final int requestStatusId;
  final int pageNumber;
  final int totalPages;
  final String? assigningId; // Tracks which card is currently being assigned

  const BrowseState({
    this.isLoading = false,
    this.isLoadMoreLoading = false,
    this.items = const [],
    this.error,
    this.searchQuery = '',
    this.requestTypeId,
    this.requestStatusId = 1, // Defaulting to status 1 as per current requirement
    this.pageNumber = 1,
    this.totalPages = 1,
    this.assigningId,
  });

  BrowseState copyWith({
    bool? isLoading,
    bool? isLoadMoreLoading,
    List<DonationRequest>? items,
    String? error,
    String? searchQuery,
    int? requestTypeId,
    bool setRequestTypeIdToNull = false, // Helper to allow setting null through copyWith
    int? requestStatusId,
    int? pageNumber,
    int? totalPages,
    String? assigningId,
    bool clearAssigningId = false,
  }) {
    return BrowseState(
      isLoading: isLoading ?? this.isLoading,
      isLoadMoreLoading: isLoadMoreLoading ?? this.isLoadMoreLoading,
      items: items ?? this.items,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
      requestTypeId: setRequestTypeIdToNull ? null : (requestTypeId ?? this.requestTypeId),
      requestStatusId: requestStatusId ?? this.requestStatusId,
      pageNumber: pageNumber ?? this.pageNumber,
      totalPages: totalPages ?? this.totalPages,
      assigningId: clearAssigningId ? null : (assigningId ?? this.assigningId),
    );
  }
}

class BrowseNotifier extends StateNotifier<BrowseState> {
  final BrowseRequestsService _service;
  final Ref _ref;
  Timer? _debounce;

  BrowseNotifier(this._service, this._ref) : super(const BrowseState()) {
    fetchRequests();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  /// Initial fetch or reset-fetch on filter/search change
  Future<void> fetchRequests({bool isRefresh = false}) async {
    if (!isRefresh) {
      state = state.copyWith(isLoading: true, error: null, pageNumber: 1);
    }
    
    try {
      final response = await _service.fetchDonationRequests(
        pageNumber: 1,
        search: state.searchQuery,
        requestTypeId: state.requestTypeId,
        requestStatusId: state.requestStatusId,
      );
      
      state = state.copyWith(
        isLoading: false,
        items: response.items,
        totalPages: response.totalPages,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Load next page for infinite scrolling
  Future<void> loadMore() async {
    if (state.isLoadMoreLoading || state.pageNumber >= state.totalPages) return;

    state = state.copyWith(isLoadMoreLoading: true);
    final nextPage = state.pageNumber + 1;

    try {
      final response = await _service.fetchDonationRequests(
        pageNumber: nextPage,
        search: state.searchQuery,
        requestTypeId: state.requestTypeId,
        requestStatusId: state.requestStatusId,
      );

      state = state.copyWith(
        isLoadMoreLoading: false,
        items: [...state.items, ...response.items],
        pageNumber: nextPage,
        totalPages: response.totalPages,
      );
    } catch (e) {
      state = state.copyWith(isLoadMoreLoading: false);
      // Optional: Handle load more error specifically
    }
  }

  /// Debounced search implementation
  void setSearchQuery(String query) {
    if (state.searchQuery == query) return;
    
    state = state.copyWith(searchQuery: query);
    
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      fetchRequests();
    });
  }

  /// Filter by request type (from dropdown)
  void setRequestType(int? typeId) {
    if (state.requestTypeId == typeId) return;
    
    // Explicitly handle null (All) since copyWith uses ?? internally
    state = state.copyWith(
      requestTypeId: typeId,
      setRequestTypeIdToNull: typeId == null,
    );
    
    fetchRequests();
  }

  /// Filter by status
  void setStatus(int statusId) {
    if (state.requestStatusId == statusId) return;
    state = state.copyWith(requestStatusId: statusId);
    fetchRequests();
  }

  /// Assign a request to the current donor
  Future<void> assignRequest(String requestId, {required void Function(String) onSuccess, required void Function(String) onError}) async {
    if (state.assigningId != null) return;

    state = state.copyWith(assigningId: requestId);
    
    try {
      final success = await _service.assignToMe(requestId);
      if (success) {
        // Invalidate myDonationsProvider to ensure latest data is fetched on dashboard
        _ref.invalidate(myDonationsProvider);
        onSuccess('Request assigned successfully');
      } else {
        onError('Failed to assign request');
      }
    } catch (e) {
      onError(e.toString());
    } finally {
      state = state.copyWith(clearAssigningId: true);
    }
  }
}

final browseNotifierProvider = StateNotifierProvider.autoDispose<BrowseNotifier, BrowseState>((ref) {
  final service = ref.read(browseRequestsServiceProvider);
  return BrowseNotifier(service, ref);
});

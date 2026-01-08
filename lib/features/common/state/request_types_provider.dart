import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/dropdown/dropdown_response.dart';
import '../../../../data/services/dropdown/dropdown_service.dart';

// State to hold list of request types, loading status, and error
class RequestTypesState {
  final bool isLoading;
  final List<DropdownItem> items;
  final String? error;

  const RequestTypesState({
    this.isLoading = false,
    this.items = const [],
    this.error,
  });

  factory RequestTypesState.initial() => const RequestTypesState();

  RequestTypesState copyWith({
    bool? isLoading,
    List<DropdownItem>? items,
    String? error,
  }) {
    return RequestTypesState(
      isLoading: isLoading ?? this.isLoading,
      items: items ?? this.items,
      error: error,
    );
  }
}

// Notifier
class RequestTypesNotifier extends StateNotifier<RequestTypesState> {
  final DropdownService _service;

  RequestTypesNotifier(this._service) : super(RequestTypesState.initial());

  Future<void> fetchRequestTypes() async {
    // Avoid re-fetching if already loaded (optional optimization)
    if (state.items.isNotEmpty) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _service.fetchDropdown('RequestTypeDocumentTypes');
      if (response.success) {
        state = state.copyWith(isLoading: false, items: response.data);
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

// Provider
final requestTypesProvider = StateNotifierProvider<RequestTypesNotifier, RequestTypesState>((ref) {
  final service = ref.read(dropdownServiceProvider);
  return RequestTypesNotifier(service);
});

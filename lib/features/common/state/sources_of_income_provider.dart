
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/dropdown/dropdown_response.dart';
import '../../../../data/services/dropdown/dropdown_service.dart';

// State to hold list of items, loading status, and error
class DropdownState {
  final bool isLoading;
  final List<DropdownItem> items;
  final String? error;

  const DropdownState({
    this.isLoading = false,
    this.items = const [],
    this.error,
  });

  factory DropdownState.initial() => const DropdownState();

  DropdownState copyWith({
    bool? isLoading,
    List<DropdownItem>? items,
    String? error,
  }) {
    return DropdownState(
      isLoading: isLoading ?? this.isLoading,
      items: items ?? this.items,
      error: error,
    );
  }
}

// Notifier
class SourcesOfIncomeNotifier extends StateNotifier<DropdownState> {
  final DropdownService _service;

  SourcesOfIncomeNotifier(this._service) : super(DropdownState.initial());

  Future<void> fetchSourcesOfIncome() async {
    // Avoid re-fetching if already loaded (optional optimization)
    if (state.items.isNotEmpty) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _service.fetchDropdown('SourcesOfIncome');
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
final sourcesOfIncomeProvider = StateNotifierProvider<SourcesOfIncomeNotifier, DropdownState>((ref) {
  final service = ref.read(dropdownServiceProvider);
  return SourcesOfIncomeNotifier(service);
});

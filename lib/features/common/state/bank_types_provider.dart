import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/dropdown/dropdown_response.dart';
import '../../../../data/services/dropdown/dropdown_service.dart';

// State to hold list of bank types, loading status, and error
class BankTypesState {
  final bool isLoading;
  final List<DropdownItem> items;
  final String? error;

  const BankTypesState({
    this.isLoading = false,
    this.items = const [],
    this.error,
  });

  factory BankTypesState.initial() => const BankTypesState();

  BankTypesState copyWith({
    bool? isLoading,
    List<DropdownItem>? items,
    String? error,
  }) {
    return BankTypesState(
      isLoading: isLoading ?? this.isLoading,
      items: items ?? this.items,
      error: error,
    );
  }
}

// Notifier
class BankTypesNotifier extends StateNotifier<BankTypesState> {
  final DropdownService _service;

  BankTypesNotifier(this._service) : super(BankTypesState.initial());

  Future<void> fetchBankTypes() async {
    // Avoid re-fetching if already loaded (optional optimization)
    if (state.items.isNotEmpty) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _service.fetchDropdown('Banktypes');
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
final bankTypesProvider = StateNotifierProvider<BankTypesNotifier, BankTypesState>((ref) {
  final service = ref.read(dropdownServiceProvider);
  return BankTypesNotifier(service);
});

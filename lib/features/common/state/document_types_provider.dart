
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/dropdown/dropdown_response.dart';
import '../../../../data/services/dropdown/dropdown_service.dart';
import 'marital_status_provider.dart'; // Reuse DropdownState

// Notifier for User Document Types
class UserDocumentTypesNotifier extends StateNotifier<DropdownState> {
  final DropdownService _service;

  UserDocumentTypesNotifier(this._service) : super(DropdownState.initial());

  Future<void> fetchDocumentTypes() async {
    if (state.items.isNotEmpty) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _service.fetchDropdown('UserDocumentTypes');
      if (response.success) {
        state = state.copyWith(isLoading: false, items: response.data);
      } else {
        state = state.copyWith(isLoading: false, error: response.message);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // Helper to get ID by label (case-insensitive safe)
  int? getTypeId(String label) {
    try {
      final item = state.items.firstWhere(
        (e) => e.label.toLowerCase() == label.toLowerCase(),
      );
      return item.id;
    } catch (_) {
      return null;
    }
  }
}

// Provider
final userDocumentTypesProvider =
    StateNotifierProvider<UserDocumentTypesNotifier, DropdownState>((ref) {
  final service = ref.read(dropdownServiceProvider);
  return UserDocumentTypesNotifier(service);
});

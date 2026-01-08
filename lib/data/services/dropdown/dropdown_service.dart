
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/http_client.dart';
import '../../models/dropdown/dropdown_request.dart';
import '../../models/dropdown/dropdown_response.dart';

final dropdownServiceProvider = Provider<DropdownService>((ref) {
  return DropdownService();
});

class DropdownService {
  final HttpClient _http = HttpClient();
  // static const String _dropdownEndpoint = '/common/dropdown'; // Moved to ApiEndpoints

  Future<DropdownResponse> fetchDropdown(String type) async {
    try {
      final request = DropdownRequest(dropdownType: type);
      final responseData = await _http.post(ApiEndpoints.dropdown, request.toJson());
      return DropdownResponse.fromJson(responseData);
    } catch (e) {
      // Re-throw or handle error as needed, but for now we follow pattern of re-throwing
      // to let Notifiers handle UI state.
      rethrow;
    }
  }
}


import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/http_client.dart';
import '../../models/donor/browse_requests_model.dart';

final browseRequestsServiceProvider = Provider<BrowseRequestsService>((ref) {
  return BrowseRequestsService();
});

class BrowseRequestsService {
  final HttpClient _http = HttpClient();

  /// Fetch paginated donation requests with filters
  /// Reuses centralized ApiException handling from HttpClient
  Future<BrowseDonationRequestsResponse> fetchDonationRequests({
    int pageNumber = 1,
    int pageSize = 50,
    String? search,
    int? requestTypeId,
    int requestStatusId = 1, 
  }) async {
    final queryParams = [
      'PageNumber=$pageNumber',
      'PageSize=$pageSize',
      'RequestStatusId=$requestStatusId',
      'Search=${Uri.encodeComponent(search ?? '')}',
      'RequestTypeId=${requestTypeId ?? ''}',
    ].join('&');

    final endpoint = '${ApiEndpoints.donationRequests}?$queryParams';
    final responseData = await _http.get(endpoint, requiresAuth: true);
    return BrowseDonationRequestsResponse.fromJson(responseData);
  }

  /// Fetch requests currently held/assigned to the donor
  Future<List<DonationRequest>> fetchMyDonations() async {
    final responseData = await _http.get(ApiEndpoints.myDonations, requiresAuth: true);
    final List<dynamic> data = responseData['data'] ?? [];
    return data.map((e) => DonationRequest.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Assign a specific request to the current donor
  Future<bool> assignToMe(String requestId) async {
    final responseData = await _http.post(
      ApiEndpoints.assignToMe(requestId),
      {'holdMinutes': 100000},
      requiresAuth: true,
    );
    return responseData['success'] as bool? ?? false;
  }

  /// Submit a donation for a specific request
  Future<bool> donateNow({
    required String requestId,
    required double amount,
    required int donationTypeId,
    required File donationDocument,
  }) async {
    final responseData = await _http.multipartPost(
      ApiEndpoints.donateNow(requestId),
      fields: {
        'requestId': requestId,
        'amount': amount.toString(),
        'donationTypeId': donationTypeId.toString(),
      },
      files: [
        MultipartFile(
          fieldName: 'donationDocument',
          file: donationDocument,
        ),
      ],
      requiresAuth: true,
    );
    return responseData['success'] as bool? ?? false;
  }
}

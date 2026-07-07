import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../domain/models/booking_model.dart';

final bookingsRepositoryProvider = Provider<BookingsRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return BookingsRepository(apiClient: apiClient);
});

class BookingsRepository {
  final ApiClient _apiClient;

  BookingsRepository({required this._apiClient});

  Future<List<BookingModel>> getBookings(String practitionerName) async {
    final response = await _apiClient.get(
      'get_mybooking_list_pract',
      queryParameters: {'pname': practitionerName},
    );

    if (response['error'] == true) {
      throw Exception(response['message'] ?? 'Failed to fetch bookings');
    }

    final data = response['data'] as List<dynamic>? ?? [];
    return data.map((json) => BookingModel.fromJson(json)).toList();
  }

  Future<bool> updateBookingStatus(String bookingId, String status) async {
    final response = await _apiClient.post(
      'update_booking_status_by_user',
      {'id': bookingId, 'status': status},
    );
    return response['error'] == false;
  }
}

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/booking_model.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return BookingRepository(dioClient.dio, ref.watch(currentUserIdProvider));
});

class BookingRepository {
  final Dio _dio;
  final String _userId;

  BookingRepository(this._dio, this._userId);

  Future<void> bookSlot(int slotId) async {
    try {
      await _dio.post(
        ApiEndpoints.bookings,
        data: {'slot_id': slotId},
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw Exception('Slot already taken');
      }
      throw Exception('Failed to book slot');
    } on Exception {
      throw Exception('Failed to book slot');
    }
  }

  Future<List<BookingModel>> getMyBookings() async {
    try {
      final response = await _dio.get(ApiEndpoints.userBookings(_userId));
      return (response.data as List)
          .map((json) => BookingModel.fromJson(json))
          .toList();
    } on Exception {
      throw Exception('Failed to load your bookings');
    }
  }

  Future<void> cancelBooking(int bookingId) async {
    try {
      await _dio.delete(ApiEndpoints.cancelBooking(bookingId));
    } on Exception {
      throw Exception('Failed to cancel booking');
    }
  }
}

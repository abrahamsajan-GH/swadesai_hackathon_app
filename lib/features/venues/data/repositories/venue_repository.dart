import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/venue_model.dart';
import '../models/slot_model.dart';

final venueRepositoryProvider = Provider<VenueRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return VenueRepository(dioClient.dio);
});

class VenueRepository {
  final Dio _dio;

  VenueRepository(this._dio);

  Future<List<VenueModel>> getVenues() async {
    try {
      final response = await _dio.get(ApiEndpoints.venues);
      return (response.data as List)
          .map((json) => VenueModel.fromJson(json))
          .toList();
    } on Exception {
      throw Exception('Failed to load venues');
    }
  }

  Future<List<SlotModel>> getVenueSlots(int venueId, String date) async {
    try {
      final response = await _dio.get(ApiEndpoints.venueSlots(venueId, date));
      return (response.data as List)
          .map((json) => SlotModel.fromJson(json))
          .toList();
    } on Exception {
      throw Exception('Failed to load slots');
    }
  }
}

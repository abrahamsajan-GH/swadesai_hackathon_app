import 'package:flutter/foundation.dart';

class ApiEndpoints {
  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:3000';
    if (defaultTargetPlatform == TargetPlatform.android) return 'http://10.0.2.2:3000';
    return 'http://localhost:3000';
  }
  static String get venues => '/venues';
  static String venueSlots(int id, String date) => '/venues/$id/slots?date=$date';
  static String get bookings => '/bookings';
  static String userBookings(String id) => '/users/$id/bookings';
  static String cancelBooking(int id) => '/bookings/$id';
}

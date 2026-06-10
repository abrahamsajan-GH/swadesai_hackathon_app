import 'package:flutter/foundation.dart';

class ApiEndpoints {
  static String get baseUrl {
    return 'https://swadesai-hackathon-app.onrender.com';
  }
  static String get venues => '/venues';
  static String venueSlots(int id, String date) => '/venues/$id/slots?date=$date';
  static String get bookings => '/bookings';
  static String userBookings(String id) => '/users/$id/bookings';
  static String cancelBooking(int id) => '/bookings/$id';
}

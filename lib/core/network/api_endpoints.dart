class ApiEndpoints {
  static const String baseUrl = 'http://10.0.2.2:3000'; 
  
  static String get venues => '/venues';
  static String venueSlots(int id, String date) => '/venues/$id/slots?date=$date';
  static String get bookings => '/bookings';
  static String userBookings(String id) => '/users/$id/bookings';
  static String cancelBooking(int id) => '/bookings/$id';
}

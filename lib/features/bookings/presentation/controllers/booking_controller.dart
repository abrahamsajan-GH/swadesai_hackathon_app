import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/booking_model.dart';
import '../../data/repositories/booking_repository.dart';
import '../../../venues/presentation/controllers/venue_controller.dart';

final myBookingsProvider = FutureProvider.autoDispose<List<BookingModel>>((ref) async {
  final repository = ref.watch(bookingRepositoryProvider);
  return repository.getMyBookings();
});

class BookingController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> bookSlot(int slotId, int venueId, String date) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(bookingRepositoryProvider);
      await repository.bookSlot(slotId);
      state = const AsyncData(null);
      ref.invalidate(venueSlotsProvider(VenueSlotParams(venueId, date)));
      ref.invalidate(myBookingsProvider);
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> cancelBooking(int bookingId) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(bookingRepositoryProvider);
      await repository.cancelBooking(bookingId);
      state = const AsyncData(null);
      ref.invalidate(myBookingsProvider);
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }
}

final bookingControllerProvider = NotifierProvider<BookingController, AsyncValue<void>>(BookingController.new);

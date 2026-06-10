import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/venue_model.dart';
import '../../data/models/slot_model.dart';
import '../../data/repositories/venue_repository.dart';

final venuesProvider = FutureProvider.autoDispose<List<VenueModel>>((ref) async {
  final repository = ref.watch(venueRepositoryProvider);
  return repository.getVenues();
});

class VenueSlotParams {
  final int venueId;
  final String date;
  VenueSlotParams(this.venueId, this.date);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VenueSlotParams &&
        other.venueId == venueId &&
        other.date == date;
  }

  @override
  int get hashCode => venueId.hashCode ^ date.hashCode;
}

final venueSlotsProvider = FutureProvider.autoDispose.family<List<SlotModel>, VenueSlotParams>((ref, params) async {
  final repository = ref.watch(venueRepositoryProvider);
  return repository.getVenueSlots(params.venueId, params.date);
});

import 'package:freezed_annotation/freezed_annotation.dart';

part 'booking_model.freezed.dart';
part 'booking_model.g.dart';

@freezed
sealed class BookingModel with _$BookingModel {
  const factory BookingModel({
    @JsonKey(name: 'booking_id') required int bookingId,
    @JsonKey(name: 'booking_time') required String bookingTime,
    @JsonKey(name: 'slot_date') required String slotDate,
    @JsonKey(name: 'start_time') required String startTime,
    @JsonKey(name: 'end_time') required String endTime,
    @JsonKey(name: 'venue_name') required String venueName,
    required String address,
    @JsonKey(name: 'image_url') String? imageUrl,
  }) = _BookingModel;

  factory BookingModel.fromJson(Map<String, dynamic> json) => _$BookingModelFromJson(json);
}


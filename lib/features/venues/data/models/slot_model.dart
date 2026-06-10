import 'package:freezed_annotation/freezed_annotation.dart';

part 'slot_model.freezed.dart';
part 'slot_model.g.dart';

@freezed
sealed class SlotModel with _$SlotModel {
  const factory SlotModel({
    required int id,
    @JsonKey(name: 'venue_id') required int venueId,
    @JsonKey(name: 'slot_date') required String slotDate,
    @JsonKey(name: 'start_time') required String startTime,
    @JsonKey(name: 'end_time') required String endTime,
    @JsonKey(name: 'is_booked') required bool isBooked,
  }) = _SlotModel;

  factory SlotModel.fromJson(Map<String, dynamic> json) => _$SlotModelFromJson(json);
}


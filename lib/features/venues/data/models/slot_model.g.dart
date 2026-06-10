// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slot_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SlotModel _$SlotModelFromJson(Map<String, dynamic> json) => _SlotModel(
  id: (json['id'] as num).toInt(),
  venueId: (json['venue_id'] as num).toInt(),
  slotDate: json['slot_date'] as String,
  startTime: json['start_time'] as String,
  endTime: json['end_time'] as String,
  isBooked: json['is_booked'] as bool,
);

Map<String, dynamic> _$SlotModelToJson(_SlotModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'venue_id': instance.venueId,
      'slot_date': instance.slotDate,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'is_booked': instance.isBooked,
    };

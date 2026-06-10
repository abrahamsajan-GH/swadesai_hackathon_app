// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BookingModel _$BookingModelFromJson(Map<String, dynamic> json) =>
    _BookingModel(
      bookingId: (json['booking_id'] as num).toInt(),
      bookingTime: json['booking_time'] as String,
      slotDate: json['slot_date'] as String,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      venueName: json['venue_name'] as String,
      address: json['address'] as String,
      imageUrl: json['image_url'] as String?,
    );

Map<String, dynamic> _$BookingModelToJson(_BookingModel instance) =>
    <String, dynamic>{
      'booking_id': instance.bookingId,
      'booking_time': instance.bookingTime,
      'slot_date': instance.slotDate,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'venue_name': instance.venueName,
      'address': instance.address,
      'image_url': instance.imageUrl,
    };

import 'package:freezed_annotation/freezed_annotation.dart';

part 'venue_model.freezed.dart';
part 'venue_model.g.dart';

@freezed
sealed class VenueModel with _$VenueModel {
  const factory VenueModel({
    required int id,
    required String name,
    required String address,
    @JsonKey(name: 'image_url') String? imageUrl,
  }) = _VenueModel;

  factory VenueModel.fromJson(Map<String, dynamic> json) => _$VenueModelFromJson(json);
}


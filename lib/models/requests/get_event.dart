import "package:freezed_annotation/freezed_annotation.dart";

part "get_event.freezed.dart";
part "get_event.g.dart";

@freezed
sealed class const GetEventRequest({
  required String roomId,
  required String eventId,
  bool unredact = false,
}) with _$GetEventRequest {
  factory GetEventRequest.fromJson(Map<String, Object?> json) =>
      _$GetEventRequestFromJson(json);
}

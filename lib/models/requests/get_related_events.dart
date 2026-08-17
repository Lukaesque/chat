import "package:freezed_annotation/freezed_annotation.dart";

part "get_related_events.freezed.dart";
part "get_related_events.g.dart";

@freezed
sealed class const GetRelatedEventsRequest({
  required String roomId,
  required String eventId,
  required String relationType,
}) with _$GetRelatedEventsRequest {
  factory GetRelatedEventsRequest.fromJson(Map<String, Object?> json) =>
      _$GetRelatedEventsRequestFromJson(json);
}

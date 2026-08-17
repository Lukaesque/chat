import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/content/content.dart";

part "send_event.freezed.dart";
part "send_event.g.dart";

@freezed
sealed class const SendEventRequest({
  required String roomId,
  required String type,
  required Content content,
  String? relatesTo,
  String? relationType,
  bool synchronous = false,
  bool disableEncryption = false,
}) with _$SendEventRequest {
  factory SendEventRequest.fromJson(Map<String, Object?> json) =>
      _$SendEventRequestFromJson(json);
}

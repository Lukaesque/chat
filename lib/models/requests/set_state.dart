import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/content/content.dart";
import "package:nexus/models/ms_duration.dart";

part "set_state.freezed.dart";
part "set_state.g.dart";

@freezed
sealed class const SetStateRequest({
  required String roomId,
  required String type,
  required String stateKey,
  required Content content,

  @JsonKey(name: "delay_ms", includeIfNull: false)
  @MSDuration()
  Duration? delay,
}) with _$SetStateRequest {
  factory SetStateRequest.fromJson(Map<String, Object?> json) =>
      _$SetStateRequestFromJson(json);
}

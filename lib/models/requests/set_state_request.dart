import "package:freezed_annotation/freezed_annotation.dart";
part "set_state_request.freezed.dart";
part "set_state_request.g.dart";

@freezed
abstract class SetStateRequest with _$SetStateRequest {
  const factory SetStateRequest({
    required String roomId,
    required String type,
    required String stateKey,
    required Map<String, dynamic> content,
    @Default(0) int delayMs,
  }) = _SetStateRequest;

  factory SetStateRequest.fromJson(Map<String, Object?> json) =>
      _$SetStateRequestFromJson(json);
}
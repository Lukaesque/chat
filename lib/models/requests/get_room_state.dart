import "package:freezed_annotation/freezed_annotation.dart";

part "get_room_state.freezed.dart";
part "get_room_state.g.dart";

@freezed
sealed class const GetRoomStateRequest({
  required String roomId,
  bool refetch = false,
  bool fetchMembers = false,
  bool includeMembers = false,
}) with _$GetRoomStateRequest {
  factory GetRoomStateRequest.fromJson(Map<String, Object?> json) =>
      _$GetRoomStateRequestFromJson(json);
}

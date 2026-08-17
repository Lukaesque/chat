import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "join_room.freezed.dart";
part "join_room.g.dart";

@freezed
sealed class const JoinRoomRequest({
  required String roomIdOrAlias,
  IList<String> via = const IList.empty(),
}) with _$JoinRoomRequest {
  factory JoinRoomRequest.fromJson(Map<String, Object?> json) =>
      _$JoinRoomRequestFromJson(json);
}

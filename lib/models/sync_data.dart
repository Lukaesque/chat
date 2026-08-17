import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/room.dart";
import "package:nexus/models/space_edge.dart";

part "sync_data.freezed.dart";
part "sync_data.g.dart";

@freezed
sealed class const SyncData({
  bool clearState = false,
  IMap<String, IMap<String, dynamic>> accountData = const IMap.empty(),
  IMap<String, Room> rooms = const IMap.empty(),
  ISet<String> leftRooms = const ISet.empty(),
  IMap<String, IList<SpaceEdge>>? spaceEdges,
  IList<String>? topLevelSpaces,
}) with _$SyncData {
  factory SyncData.fromJson(Map<String, Object?> json) =>
      _$SyncDataFromJson(json);
}

import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/event.dart";
import "package:nexus/models/read_receipt.dart";
import "package:nexus/models/room_metadata.dart";

part "room.freezed.dart";
part "room.g.dart";

@freezed
sealed class const Room({
  @JsonKey(name: "meta") RoomMetadata? metadata,

  @JsonKey(fromJson: Room.timelineTupleJsonToIMap)
  IMap<int, int?> timeline = const IMap.empty(),

  ISet<int> sticky = const ISet.empty(),

  @JsonKey(fromJson: Room.eventsJsonToIMap)
  IMap<int, Event> events = const IMap.empty(),

  bool reset = false,
  bool hasFetchedState = false,
  bool hasFetchedMembers = false,
  IMap<String, IMap<String, int>> state = const IMap.empty(),

  IMap<String, IList<ReadReceipt>> receipts = const IMap.empty(),
  bool dismissNotifications = false,
  bool hasMore = true,

  // IMap<String, AccountData> accountData,
  // IList<Notification> notifications,
}) with _$Room {
  /// [timeline] is an IMap of timelineRowId to eventRowId
  /// [events] is an IMap of eventRowId to event
  /// [sticky] is an ISet of eventRowId
  static IMap<int, int?> timelineTupleJsonToIMap(List<dynamic> json) =>
      IMap.fromEntries(
        json.map(
          (timelineTuple) => MapEntry(
            timelineTuple["timeline_rowid"],
            timelineTuple["event_rowid"],
          ),
        ),
      );

  static IMap<int, Event> eventsJsonToIMap(List<dynamic> json) =>
      IMap.fromEntries(
        json.map((eventJson) {
          final event = Event.fromJson(eventJson);
          return MapEntry(event.rowId, event);
        }),
      );

  factory Room.fromJson(Map<String, Object?> json) => _$RoomFromJson(json);
}

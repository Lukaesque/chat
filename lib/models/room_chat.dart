import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/event.dart";

part "room_chat.freezed.dart";
part "room_chat.g.dart";

@Freezed(toJson: false, fromJson: false)
@JsonSerializable()
class const RoomChat({
  required final IList<Event> events,
  required final bool hasMore,
  final HistoricalData? historicalData,
}) with _$RoomChat {
  Map<String, Object?> toJson() => _$RoomChatToJson(this);

  factory RoomChat.fromJson(Map<String, Object?> json) =>
      _$RoomChatFromJson(json);
}

@Freezed(toJson: false, fromJson: false)
@JsonSerializable()
class const HistoricalData({
  required final String end,
  required final String start,
}) with _$HistoricalData {
  Map<String, Object?> toJson() => _$HistoricalDataToJson(this);

  factory HistoricalData.fromJson(Map<String, Object?> json) =>
      _$HistoricalDataFromJson(json);
}

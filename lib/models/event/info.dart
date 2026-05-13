import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/epoch_date_time_converter.dart";
import "package:nexus/models/event/local_content.dart";
import "package:nexus/models/event/unread_type.dart";
part "info.freezed.dart";
part "info.g.dart";

@Freezed(unionKey: "type")
abstract class EventInfo with _$EventInfo {
  const factory EventInfo({
    @JsonKey(name: "rowid") required int rowId,
    @JsonKey(name: "timeline_rowid") required int timelineRowId,
    required String type,
    required String roomId,
    required String eventinfoId,
    required String sender,
    String? stateKey,
    @EpochDateTimeConverter() required DateTime timestamp,
    @JsonKey(name: "content") required IMap<String, dynamic> rawContent,
    IMap<String, dynamic>? decrypted,
    String? decryptedType,
    @Default(IMap.empty()) IMap<String, dynamic> unsigned,
    LocalContent? localContent,
    String? transactionId,
    String? redactedBy,
    String? relatesTo,
    String? relationType,
    String? decryptionError,
    String? sendError,
    @Default(IMap.empty()) IMap<String, int> reactions,
    @JsonKey(name: "last_edit_rowid") int? lastEditRowId,
    @UnreadTypeConverter() UnreadType? unreadType,
  }) = _EventInfo;

  factory EventInfo.fromJson(Map<String, Object?> json) =>
      _$EventInfoFromJson(json);
}

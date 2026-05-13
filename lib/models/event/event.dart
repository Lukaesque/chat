import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/event/info.dart";
part "event.freezed.dart";
part "event.g.dart";

@Freezed(unionKey: "type")
abstract class Event with _$Event {
  const factory Event({@JsonKey(flatten: true) required EventInfo info}) =
      _GenericEvent;

  @FreezedUnionValue("m.room.member")
  const factory Event.membership({
    @JsonKey(flatten: true) required EventInfo info,
    required String content,
  }) = _MemberEvent;

  factory Event.fromJson(Map<String, Object?> json) => _$EventFromJson(json);
}

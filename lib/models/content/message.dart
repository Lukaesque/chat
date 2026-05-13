import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/content/content.dart";
part "message.freezed.dart";
part "message.g.dart";

@freezed
abstract class MessageContent extends Content with _$MessageContent {
  static const type = "m.room.message";

  MessageContent._();
  const factory MessageContent({required String msgtype}) = _MessageContent;

  factory MessageContent.fromJson(Map<String, Object?> json) =>
      _$MessageContentFromJson(json);
}

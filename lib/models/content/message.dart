import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/info/audio.dart";
import "package:nexus/models/content/content.dart";
import "package:nexus/models/info/file.dart";
import "package:nexus/models/info/image.dart";
part "message.freezed.dart";
part "message.g.dart";

@Freezed(unionKey: "msgtype", fallbackUnion: "default")
abstract class MessageContent extends Content with _$MessageContent {
  static const type = "m.room.message";

  MessageContent._();
  const factory MessageContent({
    required String msgtype,
    required String body,
    String? format,
    String? formattedBody,
  }) = _TextMessageContent;

  @FreezedUnionValue("m.image")
  const factory MessageContent.image({
    required String msgtype,
    required String body,
    String? format,
    String? formattedBody,
    // EncryptedFile? file
    String? filename,
    ImageInfo? info,
    String? url,
  }) = _ImageMessageContent;

  @FreezedUnionValue("m.file")
  const factory MessageContent.file({
    required String msgtype,
    required String body,
    String? format,
    String? formattedBody,
    // EncryptedFile? file
    String? filename,
    FileInfo? info,
    String? url,
  }) = _FileMessageContent;

  @FreezedUnionValue("m.audio")
  const factory MessageContent.audio({
    required String msgtype,
    required String body,
    String? format,
    String? formattedBody,
    // EncryptedFile? file
    String? filename,
    AudioInfo? info,
    String? url,
  }) = _AudioMessageContent;

  @FreezedUnionValue("m.video")
  const factory MessageContent.video({
    required String msgtype,
    required String body,
    String? format,
    String? formattedBody,
    // EncryptedFile? file
    String? filename,
    AudioInfo? info,
    String? url,
  }) = _AudioMessageContent;

  @FreezedUnionValue("m.location")
  const factory MessageContent.location({
    required String msgtype,
    required String body,
    required Uri geoUri,
  }) = _LocationMessageContent;

  factory MessageContent.fromJson(Map<String, Object?> json) =>
      _$MessageContentFromJson(json);
}

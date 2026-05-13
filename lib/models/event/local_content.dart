import "package:freezed_annotation/freezed_annotation.dart";
part "local_content.g.dart";
part "local_content.freezed.dart";

@freezed
abstract class LocalContent with _$LocalContent {
  const factory LocalContent({
    String? sanitizedHtml,
    String? editSource,
    bool? wasPlaintext,
    bool? bigEmoji,
    bool? hasMath,
    bool? replyFallbackRemoved,
  }) = _LocalContent;

  factory LocalContent.fromJson(Map<String, Object?> json) =>
      _$LocalContentFromJson(json);
}

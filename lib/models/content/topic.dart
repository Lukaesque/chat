import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/content/content.dart";

part "topic.freezed.dart";
part "topic.g.dart";

@freezed
sealed class TopicContent extends Content with _$TopicContent {
  TopicContent._();
  factory TopicContent({
    required String topic,
    @JsonKey(name: "m.topic") TopicContentBlock? content,
  }) = _TopicContent;

  factory TopicContent.fromJson(Map<String, Object?> json) =>
      _$TopicContentFromJson(json);
}

@freezed
sealed class const TopicContentBlock({
  IList<TextualRepresentation> representations = const IList.empty(),
}) with _$TopicContentBlock {
  factory TopicContentBlock.fromJson(Map<String, Object?> json) =>
      _$TopicContentBlockFromJson(json);
}

@freezed
sealed class const TextualRepresentation({
  required String body,
  String mimetype = "text/plain",
}) with _$TextualRepresentation {
  factory TextualRepresentation.fromJson(Map<String, Object?> json) =>
      _$TextualRepresentationFromJson(json);
}

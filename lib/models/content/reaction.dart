import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/content/content.dart";
part "reaction.freezed.dart";
part "reaction.g.dart";

String? keyFromJson(Map<String, dynamic> json) => json["key"];

@freezed
abstract class ReactionContent extends Content with _$ReactionContent {
  ReactionContent._();
  factory ReactionContent({
    @JsonKey(fromJson: keyFromJson, name: "m.relates_to") String? key,
  }) = _ReactionContent;

  factory ReactionContent.fromJson(Map<String, Object?> json) =>
      _$ReactionContentFromJson(json);
}

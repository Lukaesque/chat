import "package:freezed_annotation/freezed_annotation.dart";

part "reactions.freezed.dart";
part "reactions.g.dart";

@freezed
sealed class const ReactionsConfig({
  required String roomId,
  required int eventRowId,
}) with _$ReactionsConfig {
  factory ReactionsConfig.fromJson(Map<String, Object?> json) =>
      _$ReactionsConfigFromJson(json);
}

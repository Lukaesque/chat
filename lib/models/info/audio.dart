import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/ms_duration.dart";

part "audio.freezed.dart";
part "audio.g.dart";

@freezed
sealed class const AudioInfo({
  @MSDuration() Duration? duration,
  @JsonKey(name: "mimetype") String? mimeType,
  int? size,
}) with _$AudioInfo {
  factory AudioInfo.fromJson(Map<String, Object?> json) =>
      _$AudioInfoFromJson(json);
}

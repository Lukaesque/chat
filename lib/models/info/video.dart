import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/ms_duration.dart";

part "video.freezed.dart";
part "video.g.dart";

@freezed
sealed class const VideoInfo({
  @JsonKey(name: "h") int? height,
  @JsonKey(name: "w") int? width,
  @JsonKey(name: "mimetype") String? mimeType,
  @MSDuration() Duration? duration,
  int? size,
}) with _$VideoInfo {
  factory VideoInfo.fromJson(Map<String, Object?> json) =>
      _$VideoInfoFromJson(json);
}

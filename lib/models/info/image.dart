import "package:freezed_annotation/freezed_annotation.dart";

part "image.freezed.dart";
part "image.g.dart";

@freezed
sealed class const ImageInfo({
  @JsonKey(name: "h") double? height,
  @JsonKey(name: "w") double? width,
  @JsonKey(name: "mimetype") String? mimeType,
  @JsonKey(name: "xyz.amorgan.blurhash") String? blurHash,
  int? size,
}) with _$ImageInfo {
  factory ImageInfo.fromJson(Map<String, Object?> json) =>
      _$ImageInfoFromJson(json);
}

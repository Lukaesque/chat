import "package:freezed_annotation/freezed_annotation.dart";

part "file.freezed.dart";
part "file.g.dart";

@freezed
sealed class const FileInfo({
  @JsonKey(name: "mimetype") String? mimeType,
  int? size,
}) with _$FileInfo {
  factory FileInfo.fromJson(Map<String, Object?> json) =>
      _$FileInfoFromJson(json);
}

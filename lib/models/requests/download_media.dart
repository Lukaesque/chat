import "package:freezed_annotation/freezed_annotation.dart";

part "download_media.freezed.dart";
part "download_media.g.dart";

@freezed
sealed class const DownloadMediaRequest({
  required Uri mxc,
  bool encrypted = false,
  bool isAvatar = false,
  bool thumbnailAvatar = false,
}) with _$DownloadMediaRequest {
  factory DownloadMediaRequest.fromJson(Map<String, Object?> json) =>
      _$DownloadMediaRequestFromJson(json);
}

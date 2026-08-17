import "package:freezed_annotation/freezed_annotation.dart";

part "upload_media.freezed.dart";
part "upload_media.g.dart";

@freezed
sealed class const UploadMediaRequest({
  required String path,
  required bool encrypt,
  String? filename,
  @JsonKey(name: "voice_message") bool isVoiceMessage = false,
  bool forceFile = false,

  // Below params only work if encodeTo is set
  String? encodeTo,
  int? resizeWidth,
  int? resizeHeight,
  int? resizePercent,
  int quality = 80,
}) with _$UploadMediaRequest {
  factory UploadMediaRequest.fromJson(Map<String, Object?> json) =>
      _$UploadMediaRequestFromJson(json);
}

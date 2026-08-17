import "package:freezed_annotation/freezed_annotation.dart";

part "user.freezed.dart";
part "user.g.dart";

@freezed
sealed class const UserConfig({String? roomId, required String userId})
    with _$UserConfig {
  factory UserConfig.fromJson(Map<String, Object?> json) =>
      _$UserConfigFromJson(json);
}

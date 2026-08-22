import "package:freezed_annotation/freezed_annotation.dart";

part "user.freezed.dart";
part "user.g.dart";

@freezed
@JsonSerializable()
class const UserConfig({final String? roomId, required final String userId})
    with _$UserConfig {
  @override
  Map<String, Object?> toJson() => _$UserConfigToJson(this);

  factory UserConfig.fromJson(Map<String, Object?> json) =>
      _$UserConfigFromJson(json);
}

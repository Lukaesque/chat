import "package:flutter/material.dart";
import "package:freezed_annotation/freezed_annotation.dart";
part "settings.freezed.dart";
part "settings.g.dart";

@freezed
abstract class Settings with _$Settings {
  const factory Settings({
    @Default(ThemeMode.light) ThemeMode theme,
    @Default(true) bool useClientSideGenerations,
    @Default(false) bool useSystemFont,
  }) = _Settings;

  factory Settings.fromJson(Map<String, Object?> json) =>
      _$SettingsFromJson(json);
}

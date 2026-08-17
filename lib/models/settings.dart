import "package:material_ui/material_ui.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "settings.freezed.dart";
part "settings.g.dart";

@freezed
sealed class const Settings({
  ThemeMode theme = ThemeMode.system,
  bool useDynamicTheming = true,
  bool linuxMobileMode = false,
}) with _$Settings {
  factory Settings.fromJson(Map<String, Object?> json) =>
      _$SettingsFromJson(json);
}

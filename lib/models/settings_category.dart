import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:material_ui/material_ui.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/setting.dart";

part "settings_category.freezed.dart";

@freezed
sealed class const SettingsCategory({
  required String title,
  required IconData icon,
  required IList<Setting> settings,
}) with _$SettingsCategory;

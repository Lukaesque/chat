import "package:freezed_annotation/freezed_annotation.dart";

part "sync_status.freezed.dart";
part "sync_status.g.dart";

@freezed
sealed class const SyncStatus({
  required SyncStatusType type,
  required String? error,
  required int errorCount,
}) with _$SyncStatus {
  factory SyncStatus.fromJson(Map<String, Object?> json) =>
      _$SyncStatusFromJson(json);
}

@JsonEnum(fieldRename: FieldRename.kebab)
enum SyncStatusType { ok, waiting, erroring, permanentlyFailed }

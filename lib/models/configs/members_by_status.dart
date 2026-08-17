import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/membership_status.dart";

part "members_by_status.freezed.dart";
part "members_by_status.g.dart";

@freezed
sealed class const MembersByStatusConfig({
  required String roomId,
  required MembershipStatus status,
}) with _$MembersByStatusConfig {
  factory MembersByStatusConfig.fromJson(Map<String, Object?> json) =>
      _$MembersByStatusConfigFromJson(json);
}

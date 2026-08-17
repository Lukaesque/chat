import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/membership_action.dart";

part "set_membership.freezed.dart";
part "set_membership.g.dart";

@freezed
sealed class const SetMembershipRequest({
  required String userId,
  required String roomId,
  String? reason,
  @JsonKey(name: "action") required MembershipAction action,
  @JsonKey(name: "msc4293_redact_events") bool redact = false,
}) with _$SetMembershipRequest {
  factory SetMembershipRequest.fromJson(Map<String, Object?> json) =>
      _$SetMembershipRequestFromJson(json);
}

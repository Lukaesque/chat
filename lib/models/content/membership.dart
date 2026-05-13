import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/content/content.dart";
import "package:nexus/models/membership_status.dart";
part "membership.freezed.dart";
part "membership.g.dart";

@freezed
abstract class MembershipContent extends Content with _$MembershipContent {
  static const type = "m.room.membership";

  MembershipContent._();
  const factory MembershipContent({
    @JsonKey(name: "displayname") required String displayName,
    required MembershipStatus membership,
    required Uri? avatarUrl,
    required String? reason,
  }) = _MembershipContent;

  factory MembershipContent.fromJson(Map<String, Object?> json) =>
      _$MembershipContentFromJson(json);
}

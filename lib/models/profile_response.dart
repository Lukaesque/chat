import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/content/membership.dart";

part "profile_response.freezed.dart";
part "profile_response.g.dart";

@freezed
sealed class const ProfileResponse({
  @JsonKey(fromJson: Profile.fromJson) required Profile profile,
  required Bio? bio,
}) with _$ProfileResponse {
  factory ProfileResponse.fromJson(Map<String, Object?> json) =>
      _$ProfileResponseFromJson(json);
}

@freezed
sealed class const Bio({required String html, String? editSource}) with _$Bio {
  factory Bio.fromJson(Map<String, Object?> json) => _$BioFromJson(json);
}

@freezed
sealed class const Profile({
  String? id,
  String? parseError,
  Uri? avatarUrl,

  @JsonKey(name: "displayname", fromJson: MembershipContent.displaynameFromJson)
  String? displayName,

  @JsonKey(readValue: Profile.readTimezone, name: "m.tz") String? timezone,

  @JsonKey(readValue: Profile.readPronouns, name: "m.pronouns")
  IList<Pronoun> pronouns = const IList.empty(),
}) with _$Profile {
  static Object? readPronouns(Map<dynamic, dynamic> map, String key) =>
      map[key] ?? map["io.fsky.nyx.pronouns"];

  static Object? readTimezone(Map<dynamic, dynamic> map, String key) =>
      map[key] ?? map["us.cloke.msc4175.tz"];

  factory Profile.fromJson(Map<String, dynamic> json) =>
      _$ProfileFromJson(json);

  factory Profile.fromJsonWithCatch(Map<String, dynamic> json) {
    try {
      return Profile.fromJson(json);
    } catch (error) {
      return _Profile(parseError: error.toString());
    }
  }
}

@freezed
sealed class const Pronoun({required String language, required String summary})
    with _$Pronoun {
  factory Pronoun.fromJson(Map<String, Object?> json) =>
      _$PronounFromJson(json);
}

import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";
part "get_auth_url.freezed.dart";
part "get_auth_url.g.dart";

@freezed
abstract class OAuthGetAuthUrl with _$OAuthGetAuthUrl {
  const factory OAuthGetAuthUrl({
    required ResponseMode responseMode,
    required Uri homeserverUrl,
    required Uri redirectUri,
    required IList<Scope> scopes,
    required String clientId,
    String? userIdHint,
  }) = _OAuthGetAuthUrl;

  factory OAuthGetAuthUrl.fromJson(Map<String, Object?> json) =>
      _$OAuthGetAuthUrlFromJson(json);
}

enum Scope {
  openid,
  email,
  @JsonValue("urn:matrix:client:api:*")
  clientApi,
}

@JsonEnum(fieldRename: .snake)
enum ResponseMode { query, fragment }

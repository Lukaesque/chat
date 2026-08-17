import "package:freezed_annotation/freezed_annotation.dart";

part "oauth_auth_code_response.freezed.dart";
part "oauth_auth_code_response.g.dart";

@freezed
sealed class const OAuthAuthCodeResponse({
  required String state,
  required String codeVerifier,
  required Uri url,
}) with _$OAuthAuthCodeResponse {
  factory OAuthAuthCodeResponse.fromJson(Map<String, Object?> json) =>
      _$OAuthAuthCodeResponseFromJson(json);
}

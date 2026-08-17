import "package:freezed_annotation/freezed_annotation.dart";

part "client_state.freezed.dart";
part "client_state.g.dart";

@freezed
sealed class const ClientState({
  required bool isInitialized,
  required bool isLoggedIn,
  required bool isVerified,
  required String? userId,
  required String? homeserverUrl,
}) with _$ClientState {
  factory ClientState.fromJson(Map<String, Object?> json) =>
      _$ClientStateFromJson(json);
}

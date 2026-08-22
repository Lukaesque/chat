import "package:freezed_annotation/freezed_annotation.dart";

part "client_state.freezed.dart";
part "client_state.g.dart";

@freezed
@JsonSerializable()
class const ClientState({
  required final bool isInitialized,
  required final bool isLoggedIn,
  required final bool isVerified,
  required final String? userId,
  required final String? homeserverUrl,
}) with _$ClientState {
  @override
  Map<String, Object?> toJson() => _$ClientStateToJson(this);

  factory ClientState.fromJson(Map<String, Object?> json) =>
      _$ClientStateFromJson(json);
}

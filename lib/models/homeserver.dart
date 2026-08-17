import "package:freezed_annotation/freezed_annotation.dart";

part "homeserver.freezed.dart";

@freezed
sealed class const Homeserver({
  required String name,
  required String description,
  required Uri url,
  required String iconUrl,
}) with _$Homeserver;

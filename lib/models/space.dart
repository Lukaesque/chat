import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/room.dart";
import "package:nexus/models/subspace.dart";

part "space.freezed.dart";

@freezed
sealed class const Space({
  required String id,
  required String title,
  IconData? icon,
  Room? room,
  required IList<Room> children,
  required IList<Subspace> subSpaces,
}) with _$Space;

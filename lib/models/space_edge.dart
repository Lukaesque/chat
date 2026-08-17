import "package:freezed_annotation/freezed_annotation.dart";

part "space_edge.freezed.dart";
part "space_edge.g.dart";

@freezed
sealed class const SpaceEdge({required String childId, bool suggested = false})
    with _$SpaceEdge {
  factory SpaceEdge.fromJson(Map<String, Object?> json) =>
      _$SpaceEdgeFromJson(json);
}

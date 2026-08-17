import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "spec_versions_response.freezed.dart";
part "spec_versions_response.g.dart";

@freezed
sealed class const SpecVersionsResponse({
  required IList<String> versions,
  required UnstableFeatures unstableFeatures,
}) with _$SpecVersionsResponse {
  factory SpecVersionsResponse.fromJson(Map<String, Object?> json) =>
      _$SpecVersionsResponseFromJson(json);
}

@freezed
sealed class const UnstableFeatures({
  @JsonKey(name: "uk.timedout.msc4494") bool msc4494 = false,
}) with _$UnstableFeatures {
  factory UnstableFeatures.fromJson(Map<String, Object?> json) =>
      _$UnstableFeaturesFromJson(json);
}

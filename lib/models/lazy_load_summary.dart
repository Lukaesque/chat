import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "lazy_load_summary.freezed.dart";
part "lazy_load_summary.g.dart";

@freezed
sealed class const LazyLoadSummary({
  required IList<String>? heroes,
  required int? joinedMemberCount,
  required int? invitedMemberCount,
}) with _$LazyLoadSummary {
  factory LazyLoadSummary.fromJson(Map<String, Object?> json) =>
      _$LazyLoadSummaryFromJson(json);
}

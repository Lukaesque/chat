import "package:freezed_annotation/freezed_annotation.dart";

part "paginate.freezed.dart";
part "paginate.g.dart";

@freezed
sealed class const PaginateRequest({
  required String roomId,
  required int? maxTimelineId,
  int limit = 20,
}) with _$PaginateRequest {
  factory PaginateRequest.fromJson(Map<String, Object?> json) =>
      _$PaginateRequestFromJson(json);
}

import "package:freezed_annotation/freezed_annotation.dart";
import "package:nexus/models/epoch_date_time_converter.dart";

part "read_receipt.freezed.dart";
part "read_receipt.g.dart";

@freezed
sealed class const ReadReceipt({
  String? roomId,
  required String userId,
  String? threadId,
  required String eventId,
  @EpochDateTimeConverter() required DateTime timestamp,
}) with _$ReadReceipt {
  factory ReadReceipt.fromJson(Map<String, Object?> json) =>
      _$ReadReceiptFromJson(json);
}

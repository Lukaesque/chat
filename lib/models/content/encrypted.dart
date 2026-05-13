import "package:nexus/models/content/content.dart";

class EncryptedContent extends Content {
  EncryptedContent();
  factory EncryptedContent.fromJson(Map<String, dynamic> json) =>
      EncryptedContent();

  static const type = "m.room.encrypted";
}

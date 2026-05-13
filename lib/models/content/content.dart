import "package:nexus/models/content/encrypted.dart";
import "package:nexus/models/content/membership.dart";
import "package:nexus/models/content/message.dart";

class Content {
  Content();
  factory Content.fromJson(Map<String, dynamic> json) => Content();

  Map<String, dynamic> toJson() => {};
  static Content fromEventJson(Map<String, dynamic> eventJson) =>
      switch (eventJson["type"]) {
        EncryptedContent.type => EncryptedContent.fromJson,
        MembershipContent.type => MembershipContent.fromJson,
        MessageContent.type => MessageContent.fromJson,
        _ => Content.fromJson,
      }(eventJson);
}

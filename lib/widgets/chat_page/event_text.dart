import "dart:convert";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/material.dart";
import "package:nexus/models/event.dart";

class EventText extends StatelessWidget {
  final Event event;
  final bool textOnly;
  final int? maxLines;
  final VoidCallback? onTapReply;
  final IList<PopupMenuEntry> Function(Event event)? getEventOptions;
  const EventText(
    this.event, {
    this.onTapReply,
    this.textOnly = false,
    this.maxLines,
    this.getEventOptions,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Text(json.encode(event.toJson())); // NEXT TODO
  }
}

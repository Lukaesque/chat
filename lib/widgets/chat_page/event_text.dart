import "package:flutter/material.dart";
import "package:nexus/models/event.dart";

class EventText extends StatelessWidget {
  final Event event;
  final bool textOnly;
  final int? maxLines;
  const EventText(
    this.event, {
    this.textOnly = false,
    this.maxLines,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    throw UnimplementedError(); // NEXT TODO
  }
}

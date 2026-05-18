import "package:flutter/material.dart";
import "package:nexus/models/event.dart";
import "package:nexus/widgets/chat_page/wrappers/reaction_row.dart";

class EventWrapper extends StatelessWidget {
  final Event event;
  final Widget child;
  final bool isFlashing;
  const EventWrapper(
    this.event,
    this.child, {
    this.isFlashing = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.all(Radius.circular(12)),
      child: AnimatedContainer(
        padding: isFlashing ? EdgeInsets.all(8) : EdgeInsets.all(0),
        color: isFlashing
            ? Theme.of(context).colorScheme.onSurface.withAlpha(50)
            : Colors.transparent,
        duration: Duration(milliseconds: 250),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            child,
            if (event.sendError != null && event.sendError != "not sent")
              Text(
                event.sendError!,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ReactionRow(event),
          ],
        ),
      ),
    );
  }
}

import "package:flutter/material.dart";
import "package:nexus/models/event.dart";
import "package:nexus/widgets/chat_page/lazy_loading/message_avatar.dart";
import "package:nexus/widgets/chat_page/lazy_loading/message_displayname.dart";
import "package:nexus/widgets/chat_page/wrappers/reaction_row.dart";
import "package:timeago/timeago.dart";

class MessageWrapper extends StatelessWidget {
  final Event event;
  final Widget child;
  final bool isGrouped;
  final bool isFlashing;
  const MessageWrapper(
    this.event,
    this.child, {
    this.isGrouped = false,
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
        child: Row(
          spacing: 8,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isGrouped ? SizedBox(width: 40) : MessageAvatar(event, height: 40),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  if (!isGrouped)
                    Row(
                      spacing: 4,
                      children: [
                        Flexible(
                          child: MessageDisplayname(
                            event,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Tooltip(
                          message: event.timestamp.toString(),
                          child: Text(
                            format(event.timestamp),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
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
          ],
        ),
      ),
    );
  }
}

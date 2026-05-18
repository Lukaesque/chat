import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/material.dart";
import "package:nexus/models/content/avatar.dart";
import "package:nexus/models/content/message.dart";
import "package:nexus/models/event.dart";
import "package:nexus/widgets/chat_page/lazy_loading/message_avatar.dart";
import "package:nexus/widgets/chat_page/lazy_loading/message_displayname.dart";
import "package:timeago/timeago.dart";

class EventText extends StatelessWidget {
  final Event event;
  final bool textOnly;
  final bool isGrouped;
  final int? maxLines;
  final VoidCallback? onTapReply;
  final IList<PopupMenuEntry> Function(Event event)? getEventOptions;
  const EventText(
    this.event, {
    this.onTapReply,
    this.textOnly = false,
    this.isGrouped = false,
    this.maxLines,
    this.getEventOptions,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timestamp = Tooltip(
      message: event.timestamp.toString(),
      child: Text(
        format(event.timestamp),
        style: theme.textTheme.labelSmall?.copyWith(color: Colors.grey),
      ),
    );

    return switch (event.content) {
      MessageContent() => Row(
        spacing: 8,
        children: [
          isGrouped ? SizedBox(width: 40) : MessageAvatar(event, height: 40),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isGrouped)
                  Row(
                    spacing: 4,
                    children: [
                      MessageDisplayname(
                        event,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Expanded(child: timestamp),
                    ],
                  ),
                Text("data"),
              ],
            ),
          ),
        ],
      ),
      AvatarContent() => Row(
        spacing: 4,
        children: [
          SizedBox(width: 4),
          Icon(Icons.numbers),
          MessageDisplayname(
            event,
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text("changed the room avatar"),
        ],
      ),
      _ => Text("AAAAA"),
    };
  }
}

// ExpandableImage(
//     url,
//     child: ClipRRect(
//       borderRadius: BorderRadius.all(Radius.circular(8)),
//       child: Image(
//         image: CachedNetworkImage(
//           url,
//           ref.watch(CrossCacheController.provider),
//           headers: ref.headers,
//         ),
//         width: width,
//         height: height,
//         loadingBuilder: (context, child, loadingProgress) =>
//             blurHash == null ? Loading() : BlurHash(hash: blurHash!),
//         errorBuilder: (context, error, stackTrace) => Center(
//           child: Text(
//             "Image Failed to Load",
//             style: TextStyle(color: Theme.of(context).colorScheme.error),
//           ),
//         ),
//       ),
//     ),
//   )

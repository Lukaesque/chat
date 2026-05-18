import "package:cross_cache/cross_cache.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:nexus/controllers/client_state_controller.dart";
import "package:nexus/controllers/cross_cache_controller.dart";
import "package:nexus/controllers/url_preview_controller.dart";
import "package:nexus/helpers/extensions/better_when.dart";
import "package:nexus/helpers/extensions/get_headers.dart";
import "package:nexus/helpers/launch_helper.dart";
import "package:nexus/models/content/avatar.dart";
import "package:nexus/models/content/content.dart";
import "package:nexus/models/content/message.dart";
import "package:nexus/models/event.dart";
import "package:nexus/widgets/chat_page/html/html.dart";
import "package:nexus/widgets/chat_page/html/quoted.dart";
import "package:nexus/widgets/chat_page/lazy_loading/message_avatar.dart";
import "package:nexus/widgets/chat_page/lazy_loading/message_displayname.dart";
import "package:nexus/widgets/link_preview.dart";
import "package:timeago/timeago.dart";
import "package:flutter_linkify/flutter_linkify.dart";

class EventText extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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
                ClipRRect(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    decoration: BoxDecoration(
                      color:
                          ref.watch(
                                ClientStateController.provider.select(
                                  (value) => value?.userId,
                                ),
                              ) ==
                              event.sender
                          ? (event.eventId.startsWith("~")
                                ? colorScheme.onPrimary
                                : colorScheme.primaryContainer)
                          : colorScheme.surfaceContainer,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Quoted( // TODO: Show replies
                        //   EventText(replyEvent textOnly: true, maxLines: 1,)
                        // ),
                        switch (event.content) {
                          Content(:final parseError?) => SelectableText(
                            "An error occurred while parsing this message:\n$parseError",
                            style: TextStyle(color: colorScheme.error),
                          ),
                          TextMessageContent(
                            :final body,
                            :final formattedBody,
                            :final format,
                          ) =>
                            Column(
                              children: [
                                format == "org.matrix.custom.html"
                                    ? Html(
                                        textStyle:
                                            event.localContent?.bigEmoji == true
                                            ? TextStyle(fontSize: 32)
                                            : null,
                                        formattedBody!.replaceAllMapped(
                                          RegExp(
                                            "(<a\\b[^>]*>.*?<\\/a>)|(\\bhttps?:\\/\\/[^\\s<]+)",
                                            caseSensitive: false,
                                            dotAll: true,
                                          ),
                                          (m) {
                                            // If it's already an <a> tag, leave it unchanged
                                            if (m.group(1) != null) {
                                              return m.group(1)!;
                                            }

                                            // Otherwise, wrap the bare URL
                                            final url = m.group(2)!;
                                            return "<a href=\"$url\">$url</a>";
                                          },
                                        ),
                                      )
                                    : Linkify(
                                        text: body,
                                        options: LinkifyOptions(
                                          humanize: false,
                                        ),
                                        onOpen: (link) => ref
                                            .watch(LaunchHelper.provider)
                                            .launchUrl(Uri.parse(link.url)),
                                        linkStyle: TextStyle(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
                                        ),
                                      ),
                                if (event.lastEditRowId != null)
                                  Text(
                                    "(edited)",
                                    style: theme.textTheme.labelSmall,
                                  ),
                                if (RegExp(
                                      r'''https?://[^\s"'<>]+''',
                                    ).allMatches(body).firstOrNull?.group(0)
                                    case final link?)
                                  LinkPreview(link),
                              ],
                            ),
                          _ => SizedBox.shrink(),
                        },
                      ],
                    ),
                  ),
                ),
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

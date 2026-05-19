import "package:collection/collection.dart";
import "package:cross_cache/cross_cache.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/material.dart";
import "package:flutter_blurhash/flutter_blurhash.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:linkify/linkify.dart";
import "package:nexus/controllers/client_state_controller.dart";
import "package:nexus/controllers/cross_cache_controller.dart";
import "package:nexus/helpers/extensions/get_headers.dart";
import "package:nexus/helpers/extensions/get_localpart.dart";
import "package:nexus/helpers/extensions/mxc_to_https.dart";
import "package:nexus/helpers/extensions/show_context_menu.dart";
import "package:nexus/helpers/extensions/show_user_popover.dart";
import "package:nexus/helpers/launch_helper.dart";
import "package:nexus/models/content/avatar.dart";
import "package:nexus/models/content/content.dart";
import "package:nexus/models/content/encrypted.dart";
import "package:nexus/models/content/membership.dart";
import "package:nexus/models/content/message.dart";
import "package:nexus/models/event.dart";
import "package:nexus/models/membership_status.dart";
import "package:nexus/widgets/chat_page/expandable_image.dart";
import "package:nexus/widgets/chat_page/html/html.dart";
import "package:nexus/widgets/chat_page/lazy_loading/message_avatar.dart";
import "package:nexus/widgets/chat_page/lazy_loading/message_displayname.dart";
import "package:nexus/widgets/link_preview.dart";
import "package:nexus/widgets/loading.dart";
import "package:nexus/widgets/players/video.dart";
import "package:nexus/widgets/players/audio.dart";
import "package:timeago/timeago.dart";
import "package:flutter_linkify/flutter_linkify.dart";

class RenderEvent extends ConsumerWidget {
  final Event event;
  final bool textOnly;
  final bool isGrouped;
  final int? maxLines;
  final VoidCallback? onTapReply;
  final IList<PopupMenuEntry> Function(Event event)? getEventOptions;
  const RenderEvent(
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
    final errorStyle = TextStyle(color: colorScheme.error);

    final timestamp = Tooltip(
      message: event.timestamp.toString(),
      child: Text(
        format(event.timestamp),
        style: theme.textTheme.labelSmall?.copyWith(color: Colors.grey),
      ),
    );
    final contextMenuCallback = getEventOptions == null
        ? null
        : (details) => context.showContextMenu(
            globalPosition: details.globalPosition,
            children: getEventOptions!(event).toList(),
          );

    final textStyle = TextStyle(
      fontSize: event.localContent?.bigEmoji == true ? 32 : null,
      fontStyle: event.content is EmoteMessageContent ? FontStyle.italic : null,
    );

    final child = event.redactedBy != null
        ? null
        : switch (event.content) {
            Content(:final parseError?) => SelectableText(
              "An error occurred while parsing this event:\n$parseError\n${parseError.stackTrace}",
              style: errorStyle,
            ),
            MessageContent() || EncryptedContent() => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                if (!textOnly)
                  if (isGrouped)
                    SizedBox(width: 40)
                  else
                    MessageAvatar(event, height: 40),
                Expanded(
                  child: Column(
                    spacing: 4,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isGrouped && !textOnly)
                        Row(
                          spacing: 4,
                          children: [
                            Flexible(
                              child: MessageDisplayname(
                                event,
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            Flexible(child: timestamp),
                          ],
                        ),
                      Card(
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

                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Quoted( // TODO: Show replies
                              //   EventText(replyEvent textOnly: true, maxLines: 1,)
                              // ),
                              switch (event.content) {
                                EncryptedContent() => Text(
                                  "Unable to decrypt event",
                                  style: errorStyle,
                                ),
                                TextMessageContent(
                                  :final body,
                                  :final formattedBody,
                                  :final format,
                                ) ||
                                NoticeMessageContent(
                                  :final body,
                                  :final formattedBody,
                                  :final format,
                                ) ||
                                EmoteMessageContent(
                                  :final body,
                                  :final formattedBody,
                                  :final format,
                                ) ||
                                ImageMessageContent(
                                  :final body,
                                  :final formattedBody,
                                  :final format,
                                ) ||
                                VideoMessageContent(
                                  :final body,
                                  :final formattedBody,
                                  :final format,
                                ) ||
                                AudioMessageContent(
                                  :final body,
                                  :final formattedBody,
                                  :final format,
                                ) ||
                                FileMessageContent(
                                  :final body,
                                  :final formattedBody,
                                  :final format,
                                ) => Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    format == "org.matrix.custom.html" &&
                                            !textOnly
                                        ? Html(
                                            textStyle: textStyle,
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
                                            style: textStyle,
                                            text: body,
                                            maxLines: maxLines,
                                            overflow: TextOverflow.ellipsis,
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

                                    if (!textOnly)
                                      if (event.content
                                          case ImageMessageContent(
                                                :final url,
                                              ) ||
                                              FileMessageContent(:final url) ||
                                              VideoMessageContent(:final url) ||
                                              AudioMessageContent(:final url))
                                        switch (url?.mxcToHttps(
                                          ref.watch(
                                            ClientStateController.provider
                                                .select(
                                                  (value) =>
                                                      value!.homeserverUrl!,
                                                ),
                                          ),
                                        )) {
                                          final url? => ConstrainedBox(
                                            constraints: BoxConstraints.loose(
                                              Size.fromWidth(500),
                                            ),
                                            child: switch (event.content) {
                                              VideoMessageContent(
                                                :final info,
                                              ) =>
                                                VideoPlayer(url, info),
                                              AudioMessageContent(
                                                :final info,
                                              ) =>
                                                AudioPlayer(url, info),
                                              // FileMessageContent(
                                              //   :final info,
                                              // ) =>
                                              //   VideoPlayer(url, info),
                                              ImageMessageContent(:final info) => ExpandableImage(
                                                url.toString(),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.all(
                                                        Radius.circular(8),
                                                      ),
                                                  child: Image(
                                                    image: CachedNetworkImage(
                                                      url.toString(),
                                                      ref.watch(
                                                        CrossCacheController
                                                            .provider,
                                                      ),
                                                      headers: ref.headers,
                                                    ),
                                                    width: info?.width,
                                                    loadingBuilder:
                                                        (
                                                          _,
                                                          child,
                                                          loadingProgress,
                                                        ) => loadingProgress == null
                                                        ? child
                                                        : switch (info?.blurHash) {
                                                            final blurHash? => SizedBox(
                                                              width:
                                                                  info?.width ??
                                                                  info?.height ??
                                                                  200,
                                                              height:
                                                                  info?.height ??
                                                                  info?.width ??
                                                                  200,
                                                              child: BlurHash(
                                                                hash: blurHash,
                                                              ),
                                                            ),
                                                            _ => Loading(),
                                                          },
                                                    errorBuilder:
                                                        (
                                                          context,
                                                          error,
                                                          stackTrace,
                                                        ) => Center(
                                                          child: Text(
                                                            "Image Failed to Load",
                                                            style: TextStyle(
                                                              color: Theme.of(
                                                                context,
                                                              ).colorScheme.error,
                                                            ),
                                                          ),
                                                        ),
                                                  ),
                                                ),
                                              ),
                                              _ => SizedBox.shrink(),
                                            },
                                          ),
                                          _ => Text(
                                            "Nexus currently cannot handle encrypted media",
                                            style: errorStyle,
                                          ),
                                        },
                                    if (event.lastEditRowId != null &&
                                        !textOnly)
                                      Text(
                                        "(edited)",
                                        style: theme.textTheme.labelSmall,
                                      ),
                                    if (linkify(body).firstWhereOrNull(
                                          (element) => element is UrlElement,
                                        )
                                        case final UrlElement link?)
                                      LinkPreview(link.url),
                                  ],
                                ),
                                MessageContent(:final body) => Row(
                                  spacing: 8,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "Unknown message type:",
                                      style: errorStyle,
                                    ),
                                    Text(body),
                                  ],
                                ),
                                _ => throw Exception("This is impossible"),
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
            MembershipContent content =>
              event.previousContent is MembershipContent &&
                      (event.previousContent as MembershipContent).status ==
                          content.status
                  ? null
                  : Row(
                      spacing: 4,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4),
                          child: Icon(Icons.people),
                        ),
                        InkWell(
                          onTapUp: (details) => context.showUserPopover(
                            content,
                            event.stateKey!,
                            globalPosition: details.globalPosition,
                          ),
                          child: Text(
                            content.displayName ?? event.stateKey!.localpart,
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          "${switch (content.status) {
                            MembershipStatus.invite => "was invited to",
                            MembershipStatus.join => "joined",
                            MembershipStatus.leave => event.sender == event.stateKey ? "left" : (event.unsigned["prev_content"]?["membership"] == "ban" ? "was unbanned from" : "was kicked from"),
                            MembershipStatus.ban => "was banned from",
                            MembershipStatus.knock => "asked to join",
                          }} the room${content.reason == null ? "" : "because ${content.reason}"}${event.sender == event.stateKey ? "" : " by "}",
                        ),
                        if (event.sender != event.stateKey)
                          MessageDisplayname(
                            event,
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                      ],
                    ),
            AvatarContent() => Row(
              spacing: 4,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(Icons.numbers),
                ),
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
            _ => null,
          };

    return child == null
        ? textOnly
              ? Text("Unknown event type", style: errorStyle)
              : SizedBox.shrink()
        : GestureDetector(
            onSecondaryTapUp: contextMenuCallback,
            onLongPressStart: contextMenuCallback,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: child,
            ),
          );
  }
}

import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:nexus/controllers/author_controller.dart";
import "package:nexus/helpers/extensions/better_when.dart";
import "package:nexus/helpers/extensions/show_user_popover.dart";
import "package:nexus/models/content/membership.dart";
import "package:nexus/models/event.dart";
import "package:nexus/widgets/avatar_or_hash.dart";

class MessageAvatar extends ConsumerWidget {
  final Event event;
  final double height;
  const MessageAvatar(this.event, {this.height = 16, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(AuthorController.provider(event))
      .betterWhen(
        data: (membership) => InkWell(
          onTapUp: (details) {
            if (event.content is MembershipContent) {
              context.showUserPopover(
                event.content as MembershipContent,
                event.stateKey!,
                globalPosition: details.globalPosition,
              );
            }
          },
          child: AvatarOrHash(
            membership.avatarUrl,
            membership.displayName,
            height: height,
          ),
        ),
        loading: () =>
            AvatarOrHash(null, event.stateKey!.substring(1), height: height),
      );
}

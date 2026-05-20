import "package:flutter/material.dart";
import "package:nexus/helpers/extensions/get_localpart.dart";
import "package:nexus/helpers/extensions/show_user_popover.dart";
import "package:nexus/models/content/membership.dart";
import "package:nexus/models/event.dart";
import "package:nexus/models/membership_status.dart";
import "package:nexus/widgets/lazy_loading/message_displayname.dart";

class MembershipRenderer extends StatelessWidget {
  final Event event;
  const MembershipRenderer(this.event, {super.key});

  @override
  Widget build(BuildContext context) {
    assert(
      event.content is MembershipContent,
      "Make sure to only pass membership events to MembershipRenderer",
    );

    return switch (event.content) {
      MembershipContent content => Row(
        spacing: 8,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(Icons.people),
          ),
          Expanded(
            child: Wrap(
              spacing: 4,
              children: [
                InkWell(
                  onTapUp: (details) => context.showUserPopover(
                    content,
                    event.stateKey!,
                    globalPosition: details.globalPosition,
                  ),
                  child: Text(
                    overflow: TextOverflow.ellipsis,
                    content.displayName ?? event.stateKey!.localpart,
                    maxLines: 1,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  "${switch (content.status) {
                    MembershipStatus.invite => "was invited to",
                    MembershipStatus.join => "joined",
                    MembershipStatus.leave => event.sender == event.stateKey ? "left" : (event.unsigned["prev_content"]?["membership"] == "ban" ? "was unbanned from" : "was kicked from"),
                    MembershipStatus.ban => "was banned from",
                    MembershipStatus.knock => "asked to join",
                  }} the room${event.sender == event.stateKey ? "" : " by "}",
                ),
                if (event.sender != event.stateKey)
                  MessageDisplayname(
                    event,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                if (content.reason != null) Text("for \"${content.reason}\""),
              ],
            ),
          ),
        ],
      ),
      _ => SizedBox.shrink(),
    };
  }
}

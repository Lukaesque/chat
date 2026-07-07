import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/material.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:nexus/controllers/pinned_events_controller.dart";
import "package:nexus/models/event.dart";
import "package:nexus/widgets/loading.dart";
import "package:nexus/widgets/renderers/event.dart";

class PinnedEventsDrawer extends HookConsumerWidget {
  final String roomId;
  final IList<PopupMenuEntry> Function(Event event)? getEventOptions;
  const PinnedEventsDrawer(this.roomId, {this.getEventOptions, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pinsAsync = ref.watch(PinnedEventsController.provider(roomId));
    final theme = Theme.of(context);

    return Column(
      children: [
        if (Scaffold.of(context).hasEndDrawer)
          AppBar(
            scrolledUnderElevation: 0,
            leading: Icon(Icons.pin),
            title: Text("Pinned Messages"),
            actionsPadding: .only(right: 4),
            actions: [
              IconButton(
                onPressed: Scaffold.of(context).closeEndDrawer,
                icon: Icon(Icons.close),
                tooltip: "Close pinned messages",
              ),
            ],
          ),
        Expanded(
          child: switch (pinsAsync) {
            AsyncData(:final value) when value.isEmpty => Center(
              child: Column(
                children: [
                  Icon(
                    Icons.push_pin_outlined,
                    size: 48,
                    color: theme.colorScheme.surfaceContainerHigh,
                  ),
                  SizedBox(height: 12),
                  Text(
                    "No pinned messages.",
                    style: theme.textTheme.headlineSmall,
                  ),
                ],
              ),
            ),
            AsyncData(:final value) => ListView.builder(
              padding: .symmetric(vertical: 18),
              itemCount: value.length,
              itemBuilder: (context, index) {
                final event = value[index];

                return Card(
                  margin: .only(bottom: 8),
                  child: InkWell(
                    borderRadius: .circular(12),
                    onTap: () {
                      Navigator.pop(context);
                      // TODO: // Close drawer, then scroll to the message
                    },
                    child: Padding(
                      padding: .all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.push_pin,
                            size: 16,
                            color: theme.colorScheme.primary,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: EventRenderer(
                              event,
                              textOnly: true,
                              maxLines: 2,
                              isGrouped: false,
                              getEventOptions: getEventOptions,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            AsyncLoading() => Center(child: Loading()),
            AsyncError(:final error) => Center(
              child: Column(
                children: [
                  Icon(Icons.error_outline, color: theme.colorScheme.error),
                  SizedBox(height: 8),
                  Text("$error"),
                ],
              ),
            ),
          },
        ),
      ],
    );
  }
}

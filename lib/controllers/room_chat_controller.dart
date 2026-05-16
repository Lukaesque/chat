import "dart:async";
import "package:collection/collection.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:fluttertagger/fluttertagger.dart";
import "package:nexus/controllers/client_controller.dart";
import "package:nexus/controllers/rooms_controller.dart";
import "package:nexus/models/content/reaction.dart";
import "package:nexus/models/event.dart";
import "package:nexus/models/requests/get_related_events_request.dart";
import "package:nexus/models/requests/get_room_state_request.dart";
import "package:nexus/models/requests/paginate_request.dart";
import "package:nexus/models/requests/redact_event_request.dart";
import "package:nexus/models/relation_type.dart";
import "package:nexus/models/requests/send_event_request.dart";
import "package:nexus/models/requests/send_message_request.dart";
import "package:nexus/models/room.dart";

class RoomChatController extends AsyncNotifier<IList<Event>> {
  final String roomId;
  RoomChatController(this.roomId);

  @override
  Future<IList<Event>> build() async {
    final client = ref.watch(ClientController.provider.notifier);
    final room = ref.watch(RoomsController.provider)[roomId];
    if (room == null) return const IList.empty();

    final state = await client.getRoomState(
      GetRoomStateRequest(roomId: roomId),
    );

    ref
        .read(RoomsController.provider.notifier)
        .update(
          {
            roomId: Room(
              events: state,
              state: state.fold(
                const IMap.empty(),
                (previousValue, stateEvent) => previousValue.add(
                  stateEvent.type.type,
                  (previousValue[stateEvent.type.type] ?? const IMap.empty())
                      .addAll(
                        IMap({
                          if (stateEvent.stateKey != null)
                            stateEvent.stateKey!: stateEvent.rowId,
                        }),
                      ),
                ),
              ),
            ),
          }.toIMap(),
          const ISet.empty(),
        );

    // While there are under 20 messages, try up to load more messages until there's no more or we have 20 messages.
    if (room.hasMore && room.events.length < 20) {
      loadOlder();
    }

    return room.timeline
        .map(
          (timeline) => room.events.firstWhereOrNull(
            (event) => event.rowId == timeline.eventRowId,
          ),
        )
        .nonNulls
        .toIList();
  }

  Future<void> deleteMessage(Event event, {String? reason}) => ref
      .watch(ClientController.provider.notifier)
      .redactEvent(
        RedactEventRequest(
          eventId: event.eventId,
          roomId: roomId,
          reason: reason,
        ),
      );

  Future<bool> loadOlder() async {
    final response = await ref
        .watch(ClientController.provider.notifier)
        .paginate(
          PaginateRequest(
            roomId: roomId,
            maxTimelineId: ref
                .read(RoomsController.provider)[roomId]
                ?.timeline
                .firstOrNull
                ?.timelineRowId,
          ),
        );

    ref
        .watch(RoomsController.provider.notifier)
        .update(
          IMap({
            roomId: Room(
              events: response.events.addAll(response.relatedEvents),
              hasMore: response.hasMore,
              timeline: response.events
                  .map(
                    (event) => TimelineRowTuple(
                      timelineRowId: event.timelineRowId,
                      eventRowId: event.rowId,
                    ),
                  )
                  .toIList(),
            ),
          }),
          const ISet.empty(),
          addToNewEvents: false,
        );

    return response.hasMore;
  }

  Future<void> send(
    String text, {
    bool shouldMention = true,
    required IList<Tag> tags,
    required RelationType relationType,
    Event? relation,
  }) async {
    var taggedMessage = text;

    for (final tag in tags) {
      final escaped = RegExp.escape(tag.id);
      final pattern = RegExp(r"@+(" + escaped + r")(#[^#]*#)?");

      taggedMessage = taggedMessage.replaceAllMapped(
        pattern,
        (match) => match.group(1)!,
      );
    }

    final client = ref.watch(ClientController.provider.notifier);
    final event = await client.sendMessage(
      SendMessageRequest(
        roomId: roomId,
        mentions: Mentions(
          userIds: [
            if (shouldMention == true &&
                relation != null &&
                relationType == RelationType.reply)
              relation.sender,
          ].toIList(),
          room: taggedMessage.contains("@room"),
        ),
        text: taggedMessage,
        relation: relation == null
            ? null
            : Relation(eventId: relation.eventId, relationType: relationType),
      ),
    );

    // state  = state TODO
  }

  Future<void> scrollToEvent(Event event) async {
    // TODO: Impl
    // final controller = await future;
    // Future<void> setFlashing(bool flashing) => controller.updateMessage(
    //   message,
    //   message.copyWith(
    //     metadata: {...(message.metadata ?? {}), "flashing": flashing},
    //   ),
    // );

    // await setFlashing(true);
    // Timer(Duration(seconds: 1), () => setFlashing(false));

    // return await controller.scrollToMessage(message.id);
  }

  Future<void> removeReaction(
    String reaction,
    Event event,
    String userId,
  ) async {
    final client = ref.watch(ClientController.provider.notifier);
    final allReactionEvents = await client.getRelatedEvents(
      GetRelatedEventsRequest(
        roomId: roomId,
        eventId: event.eventId,
        relationType: "m.annotation",
      ),
    );

    final reactionEvents = allReactionEvents
        ?.where((event) => event.redactedBy == null)
        .toIList();

    final reactionEvent = reactionEvents?.firstWhereOrNull(
      (event) => switch (event.content) {
        ReactionContent(:final key) =>
          key == reaction && event.sender == userId,
        _ => false,
      },
    );

    if (reactionEvent != null) {
      await ref
          .watch(ClientController.provider.notifier)
          .redactEvent(
            RedactEventRequest(eventId: reactionEvent.eventId, roomId: roomId),
          );
    }
  }

  Future<void> sendReaction(String reaction, Event event) async {
    final client = ref.watch(ClientController.provider.notifier);

    await client.sendEvent(
      SendEventRequest(
        roomId: roomId,
        type: "m.reaction",
        content: {
          "m.relates_to": {
            "event_id": event.eventId,
            "rel_type": "m.annotation",
            "key": reaction,
          },
        },
        synchronous: true,
        disableEncryption: true,
      ),
    );
  }

  static final provider = AsyncNotifierProvider.family
      .autoDispose<RoomChatController, IList<Event>, String>(
        RoomChatController.new,
      );
}

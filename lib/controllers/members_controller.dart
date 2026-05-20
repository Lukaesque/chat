import "package:collection/collection.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:nexus/controllers/client_controller.dart";
import "package:nexus/controllers/rooms_controller.dart";
import "package:nexus/controllers/selected_room_controller.dart";
import "package:nexus/models/content/content.dart";
import "package:nexus/models/event.dart";
import "package:nexus/models/requests/get_room_state_request.dart";

class MembersController extends AsyncNotifier<IList<Event>> {
  @override
  Future<IList<Event>> build() async {
    final data = ref.watch(
      SelectedRoomController.provider.select(
        (value) => value?.metadata == null
            ? null
            : (
                value!.metadata!.id,
                value.metadata!.hasMemberList,
                value.hasFetchedMembers,
              ),
      ),
    );
    if (data == null) return const IList.empty();

    if (!data.$3) {
      final fetchedState = await ref
          .watch(ClientController.provider.notifier)
          .getRoomState(
            GetRoomStateRequest(
              roomId: data.$1,
              fetchMembers: data.$2 == false,
              includeMembers: true,
            ),
          );

      ref
          .read(RoomsController.provider.notifier)
          .addState(data.$1, fetchedState, isMembers: true);
    }

    final room = ref.watch(
      RoomsController.provider.select((value) => value[data.$1]),
    );

    return room?.state[EventType.membership.type]?.values
            .map(
              (rowId) =>
                  room.events.firstWhereOrNull((event) => event.rowId == rowId),
            )
            .nonNulls
            .toIList() ??
        const IList.empty();
  }

  static final provider =
      AsyncNotifierProvider.autoDispose<MembersController, IList<Event>>(
        MembersController.new,
      );
}

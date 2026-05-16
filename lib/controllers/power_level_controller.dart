import "package:collection/collection.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:nexus/controllers/client_state_controller.dart";
import "package:nexus/controllers/selected_room_controller.dart";
import "package:nexus/models/configs/power_level_config.dart";
import "package:nexus/models/content/content.dart";
import "package:nexus/models/content/power_levels.dart";
import "package:nexus/models/requests/membership_action.dart";

class PowerLevelController extends Notifier<bool> {
  final PowerLevelConfig config;
  PowerLevelController(this.config);

  @override
  bool build() {
    final room = ref.watch(SelectedRoomController.provider);
    final event = room?.events.firstWhereOrNull(
      (event) => event.rowId == room.state[EventType.powerLevels.type]?[""],
    );
    final user = ref.watch(ClientStateController.provider)?.userId;
    if (user == null || event?.content is! PowerLevelsContent) return false;

    final content = event?.content as PowerLevelsContent;

    int powerLevelOf(String userId) =>
        content.users[userId] ?? content.usersDefault;

    final userLevel = powerLevelOf(user);
    final targetLevel = config.targetUser != null
        ? powerLevelOf(config.targetUser!)
        : null;

    if (config.action != null) {
      return switch (config.action!) {
        MembershipAction.invite => userLevel >= content.invite,

        MembershipAction.kick =>
          targetLevel != null &&
              userLevel >= content.kick &&
              userLevel > targetLevel,

        MembershipAction.ban =>
          targetLevel != null &&
              userLevel >= content.ban &&
              userLevel > targetLevel,

        MembershipAction.unban => userLevel >= content.ban,
      };
    }

    if (config.eventType == "m.room.redaction") {
      return userLevel >= content.redact;
    }

    final requiredLevel =
        content.events[config.eventType] ??
        (config.isStateEvent ? content.stateDefault : content.eventsDefault);

    return userLevel >= requiredLevel;
  }

  static final provider = NotifierProvider.autoDispose
      .family<PowerLevelController, bool, PowerLevelConfig>(
        PowerLevelController.new,
      );
}

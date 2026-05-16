import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:nexus/controllers/members_controller.dart";
import "package:nexus/models/content/membership.dart";
import "package:nexus/models/event.dart";
import "package:nexus/models/membership_status.dart";

class MembersByTypeController extends AsyncNotifier<IList<Event>> {
  final MembershipStatus filterStatus;
  MembersByTypeController(this.filterStatus);

  @override
  Future<IList<Event>> build() => ref.watch(
    MembersController.provider.selectAsync(
      (members) => members
          .where(
            (membership) => switch (membership.content) {
              MembershipContent(:final status) => filterStatus == status,
              _ => false,
            },
          )
          .toIList(),
    ),
  );

  static final provider =
      AsyncNotifierProvider.family<
        MembersByTypeController,
        IList<Event>,
        MembershipStatus
      >(MembersByTypeController.new);
}

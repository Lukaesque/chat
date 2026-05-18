import "dart:async";
import "package:collection/collection.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:nexus/controllers/members_controller.dart";
import "package:nexus/controllers/profile_controller.dart";
import "package:nexus/helpers/extensions/get_localpart.dart";
import "package:nexus/models/content/membership.dart";
import "package:nexus/models/membership_status.dart";

class UserController extends AsyncNotifier<MembershipContent> {
  final String userId;
  UserController(this.userId);

  @override
  Future<MembershipContent> build() async {
    final member = await ref.watch(
      MembersController.provider.selectAsync(
        (value) => value.firstWhereOrNull(
          (membership) => membership.stateKey == userId,
        ),
      ),
    );

    if (member?.content is MembershipContent) {
      return member!.content as MembershipContent;
    }

    final profile = await ref.watch(ProfileController.provider(userId).future);
    return MembershipContent(
      status: MembershipStatus.leave,
      avatarUrl: profile.avatarUrl,
      displayName: profile.displayName ?? userId.localpart,
    );
  }

  static final provider =
      AsyncNotifierProvider.family<UserController, MembershipContent, String>(
        UserController.new,
      );
}

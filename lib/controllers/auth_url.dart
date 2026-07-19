import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:nexus/controllers/client.dart";
import "package:nexus/controllers/client_id.dart";

class AuthUrlController extends AsyncNotifier<Uri> {
  static const prefString = "auth_url";

  final Uri homeserver;
  AuthUrlController(this.homeserver);

  @override
  Future<Uri> build() async {
    final fetched = await ref
        .watch(ClientController.provider.notifier)
        .getAuthUrl(
          .new(
            homeserverUrl: homeserver,
            redirectUri: Uri.https("nexus.federated.nexus"),
            responseMode: .query,
            scopes: .new([.clientApi]),
            clientId: await ref.watch(
              ClientIdController.provider(homeserver).future,
            ),
          ),
        );

    return fetched.url;
  }

  static final provider = AsyncNotifierProvider.autoDispose
      .family<AuthUrlController, Uri, Uri>(AuthUrlController.new);
}

import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:nexus/controllers/client.dart";
import "package:nexus/controllers/shared_prefs.dart";

class ClientIdController extends AsyncNotifier<String> {
  static const prefString = "client_id";

  final Uri homeserver;
  ClientIdController(this.homeserver);

  @override
  Future<String> build() async {
    final prefs = await ref.watch(SharedPrefsController.provider.future);
    final fromPref = prefs.getString(prefString);

    if (fromPref != null) return fromPref;

    final fetched = await ref
        .watch(ClientController.provider.notifier)
        .registerClient(
          .new(
            clientName: "Nexus",
            applicationType: .native,
            grantTypes: .new([.authorizationCode, .refreshToken]),
            responseTypes: .new([.code]),
            logoUri: Uri.https(
              "nexus.federated.nexus",
              "raw/branch/main/assets/mobile.svg",
            ),
            homeserverUrl: homeserver,
            clientUri: Uri.https("nexus.federated.nexus"),
            redirectUris: .new([.https("nexus.federated.nexus")]),
          ),
        );

    await prefs.setString(prefString, fetched);

    return fetched;
  }

  static final provider = AsyncNotifierProvider.autoDispose
      .family<ClientIdController, String, Uri>(ClientIdController.new);
}

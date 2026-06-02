import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:nexus/models/client_state.dart";

class ClientStateController extends Notifier<ClientState?> {
  @override
  Null build() => null;

  void set(ClientState newState) {
    state = newState;
  }

  void setHomeServer(String homeserver){
    state = .new(isInitialized: state?.isInitialized ?? false,
     isLoggedIn: state?.isLoggedIn ?? false,
      isVerified: state?.isVerified ?? false,
       userId: state?.userId,
        homeserverUrl: homeserver);
  }

  static final provider = NotifierProvider<ClientStateController, ClientState?>(
    ClientStateController.new,
  );
}

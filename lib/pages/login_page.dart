import "package:flutter/material.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:nexus/controllers/client_controller.dart";
import "package:nexus/controllers/client_state_controller.dart";
import "package:nexus/models/requests/login_request.dart";
import "package:nexus/widgets/appbar.dart";

class LoginPage extends HookConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final client = ref.watch(ClientController.provider.notifier);
    final isLoggingIn = useState(false);
    final homeserverUrl = ref.watch(ClientStateController.provider)?.homeserverUrl;

    if(homeserverUrl == null || homeserverUrl.trim().isEmpty) {
      throw Exception("Homeserver URL must be set for login.");
    }

    final theme = Theme.of(context);

    final username = useTextEditingController();
    final password = useTextEditingController();

    return Scaffold(
      appBar: Appbar(),
      body: AlertDialog(
        title: Text("Login"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Enter your login credentials:",
            ),
            SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(label: Text("Username")),
              controller: username,
            ),
            SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(label: Text("Password")),
              controller: password,
              obscureText: true,
            ),          
          ],
        ),
        actions: [
          TextButton(
            onPressed: isLoggingIn.value
                ? null
                : () async {
                    isLoggingIn.value = true;
                    final error = await client.login(
                      LoginRequest(
                        username: username.text,
                        password: password.text,
                        homeserverUrl: homeserverUrl,
                      ),
                    );

                    if (error != null && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            "Login failed. Is your password right?\nError: $error",
                            style: TextStyle(
                              color: theme.colorScheme.onErrorContainer,
                            ),
                          ),
                          backgroundColor: theme.colorScheme.errorContainer,
                        ),
                      );
                      isLoggingIn.value = false;
                    }
                },
            child: Text("Sign In"),
          ),
        ],
      ),
    );
  }
}

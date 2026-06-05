import "package:flutter/material.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:nexus/controllers/client_controller.dart";
import "package:nexus/models/requests/login_request.dart";
import "package:nexus/widgets/appbar.dart";

class LoginPage extends HookConsumerWidget {
  final Uri homeserver;

  const LoginPage({super.key, required this.homeserver});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final client = ref.watch(ClientController.provider.notifier);
    final isLoggingIn = useState(false);
    final hasError = useState(false);
    final passwordFocusNode = useFocusNode();

    final theme = Theme.of(context);

    final username = useTextEditingController();
    final password = useTextEditingController();

    Future<void> tryLogin() async {
      if (isLoggingIn.value) return;
      isLoggingIn.value = true;
      hasError.value = false;

      final error = await client.login(
        LoginRequest(
          username: username.text,
          password: password.text,
          homeserverUrl: homeserver.origin,
        ),
      );

      if (!context.mounted) return;

      if (error != null) {
        hasError.value = true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Login failed. Is your password right?\nError: $error",
              style: TextStyle(color: theme.colorScheme.onErrorContainer),
            ),
            backgroundColor: theme.colorScheme.errorContainer,
          ),
        );
        isLoggingIn.value = false;
      } else {
        Navigator.of(context).pop();
      }
      passwordFocusNode.requestFocus();
      isLoggingIn.value = false;
    }

    return Scaffold(
      appBar: Appbar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: AlertDialog(
        title: Text("Login to ${homeserver.host}"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Enter your login credentials:"),
            SizedBox(height: 12),
            TextField(
              autofocus: true,
              textInputAction: TextInputAction.next,
              onChanged: (newVal) {
                if (hasError.value) {
                  hasError.value = false;
                }
              },
              decoration: InputDecoration(
                label: Text("Username"),
                focusedBorder: hasError.value
                    ? OutlineInputBorder(
                        borderSide: BorderSide(color: theme.colorScheme.error),
                      )
                    : null,
                enabledBorder: hasError.value
                    ? OutlineInputBorder(
                        borderSide: BorderSide(color: theme.colorScheme.error),
                      )
                    : null,
              ),
              controller: username,
            ),
            SizedBox(height: 12),
            TextField(
              focusNode: passwordFocusNode,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => tryLogin(),
              onChanged: (newVal) {
                if (hasError.value) {
                  hasError.value = false;
                }
              },
              selectAllOnFocus: true,
              decoration: InputDecoration(
                label: Text("Password"),
                focusedBorder: hasError.value
                    ? OutlineInputBorder(
                        borderSide: BorderSide(color: theme.colorScheme.error),
                      )
                    : null,
                enabledBorder: hasError.value
                    ? OutlineInputBorder(
                        borderSide: BorderSide(color: theme.colorScheme.error),
                      )
                    : null,
              ),
              controller: password,
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: hasError.value ? null : () => tryLogin(),
            child: Text("Sign In"),
          ),
        ],
      ),
    );
  }
}

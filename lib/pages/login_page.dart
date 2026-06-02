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
    final userNameFocusNode = useFocusNode();
    final passwordFocusNode = useFocusNode();

    //This is the safe way to request things directly after page load.
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        userNameFocusNode.requestFocus();
      });
      return null;
    }, []); 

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
          homeserverUrl: homeserver.origin
        )
      );

      if (!context.mounted) return;

      if (error != null) {
        hasError.value = true;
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
      else{
        Navigator.pop(context);
      }
      passwordFocusNode.requestFocus();
      isLoggingIn.value = false;
    }

    return Scaffold(
      appBar: Appbar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context)
          ),
      ),
      body: AlertDialog(
        title: Text("Login to ${homeserver.host}"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Enter your login credentials:",
            ),
            SizedBox(height: 12),
            TextField(
              focusNode: userNameFocusNode,
              textInputAction: TextInputAction.next,
              onChanged: (newVal) {
                if (hasError.value) {
                  hasError.value = false;
                }
              },
              decoration: InputDecoration(
                label: Text("Username"),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    width: hasError.value ? 4 : 2,
                    color: hasError.value 
                    ? theme.colorScheme.error
                    : theme.colorScheme.primary
                  ),
                )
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
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    width: hasError.value ? 4 : 2,
                    color: hasError.value
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary
                  )
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    width: hasError.value ? 4 : 2,
                    color: hasError.value 
                    ? theme.colorScheme.error
                    : theme.colorScheme.primary
                  ),
                )
              ),
              controller: password,
              obscureText: true,
            ),          
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => tryLogin(),
            child: Text("Sign In"),
          ),
        ],
      ),
    );
  }
}

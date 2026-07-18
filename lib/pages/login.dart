import "package:flutter/material.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:nexus/controllers/client.dart";
import "package:nexus/controllers/client_id_controller.dart";
import "package:nexus/helpers/extensions/better_when.dart";
import "package:nexus/widgets/appbar.dart";
import "package:nexus/helpers/required_validator_helper.dart";

class LoginPage extends HookConsumerWidget {
  final Uri homeserver;
  const LoginPage({super.key, required this.homeserver});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: ref
        .watch(ClientIdController.provider)
        .betterWhen(data: (value) => Text(value)),
  );
}

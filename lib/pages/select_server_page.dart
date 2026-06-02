import "package:flutter/material.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:nexus/controllers/client_controller.dart";
import "package:nexus/helpers/launch_helper.dart";
import "package:nexus/models/homeserver.dart";
import "package:nexus/pages/login_page.dart";
import "package:nexus/widgets/appbar.dart";
import "package:nexus/widgets/divider_text.dart";
import "package:nexus/widgets/loading.dart";

class SelectServerPage extends HookConsumerWidget {
  const SelectServerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final client = ref.watch(ClientController.provider.notifier);
    final hasError = useState(false);
    final isLoading = useState(false);
    final homeserverFocusNode = useFocusNode();

    final launch = ref.watch(LaunchHelper.provider).launchUrl;
    final homeserverUrl = useTextEditingController();

    Future<void> setHomeserver(Uri? newHomeserver) async {
      isLoading.value = true;

      if (newHomeserver?.hasScheme == false) {
        newHomeserver = Uri.https(newHomeserver!.path);
      }

      final newUrl = newHomeserver == null
          ? null
          : await client.discoverHomeserver(newHomeserver);

      if (context.mounted) {
        if (newUrl == null) {
          hasError.value = true;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "Homeserver verification failed. Is your homeserver down?",
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
              backgroundColor: theme.colorScheme.errorContainer,
            ),
          );
        } else {
          homeserverUrl.text = newHomeserver!.origin;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => LoginPage(homeserver: Uri.parse(newUrl)),
            ),
          );
        }
      }

      if (context.mounted) {
        homeserverFocusNode.requestFocus();
        isLoading.value = false;
      }
    }

    return Scaffold(
      appBar: Appbar(),
      body: isLoading.value
          ? const Loading()
          : Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 600),
                child: Column(
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset("assets/icon.svg", width: 128),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Nexus",
                                style: theme.textTheme.displayMedium,
                              ),
                              Text(
                                "A Simple Matrix Client",
                                style: theme.textTheme.headlineMedium,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(vertical: 12),
                      child: Divider(),
                    ),
                    DividerText("Enter a homeserver domain:"),
                    Row(
                      spacing: 8,
                      children: [
                        Expanded(
                          child: TextField(
                            focusNode: homeserverFocusNode,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) =>
                                setHomeserver(Uri.tryParse(homeserverUrl.text)),
                            onChanged: (newVal) {
                              if (hasError.value) {
                                hasError.value = false;
                              }
                            },
                            controller: homeserverUrl,
                            decoration: InputDecoration(
                              labelText: "Homeserver URL (e.g. matrix.org)",
                              hintText: "e.g. matrix.org",
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  width: hasError.value ? 4 : 2,
                                  color: hasError.value
                                      ? theme.colorScheme.error
                                      : theme.colorScheme.primary,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  width: hasError.value ? 4 : 2,
                                  color: hasError.value
                                      ? theme.colorScheme.error
                                      : theme.colorScheme.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        IconButton.filled(
                          tooltip: "Confirm homeserver choice",
                          onPressed: isLoading.value
                              ? null
                              : () => setHomeserver(
                                  Uri.tryParse(homeserverUrl.text),
                                ),
                          icon: Icon(Icons.check),
                        ),
                      ],
                    ),
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.only(top: 12),
                        children: [
                          DividerText(
                            "Or, choose from some popular homeservers:",
                          ),
                          ...(<Homeserver>[
                            Homeserver(
                              name: "Matrix.org",
                              description:
                                  "The Matrix.org Foundation offers the matrix.org homeserver as an easy entry point for anyone wanting to try out Matrix.",
                              url: Uri.https("matrix.org"),
                              iconUrl:
                                  "https://raw.githubusercontent.com/element-hq/logos/refs/heads/master/matrix/matrix-favicon${Theme.brightnessOf(context) == Brightness.dark ? "-white" : ""}.png",
                            ),
                            Homeserver(
                              name: "Federated Nexus",
                              description:
                                  "Federated Nexus is a community resource hosting multiple FOSS (especially federated) services, including Matrix and Forgejo. By the same developers who made Nexus client.",
                              url: Uri.https("federated.nexus"),
                              iconUrl:
                                  "https://federated.nexus/images/icon.png",
                            ),
                            Homeserver(
                              name: "Unredacted",
                              description:
                                  "Unredacted is a 501(c)(3) non-profit organization that builds Internet infrastructure and services to help people evade censorship and protect their right to privacy.",
                              url: Uri.https(
                                "unredacted.org",
                                "services/si/matrix",
                              ),
                              iconUrl: "https://unredacted.org/favicon.ico",
                            ),
                            Homeserver(
                              name: "Lorem ipsum",
                              description:
                                  "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.",
                              url: Uri.https("loremipsum.io"),
                              iconUrl: "https://loremipsum.io/favicon.ico",
                            ),
                          ].map(
                            (homeserver) => Card(
                              child: ListTile(
                                title: Text(homeserver.name),
                                leading: Image.network(
                                  homeserver.iconUrl,
                                  errorBuilder: (_, _, _) => SizedBox.shrink(),
                                  height: 32,
                                ),
                                subtitle: Text(homeserver.description),
                                onTap: isLoading.value
                                    ? null
                                    : () => setHomeserver(homeserver.url),
                                trailing: IconButton(
                                  tooltip: "Launch homeserver info page",
                                  onPressed: () => launch(homeserver.url),
                                  icon: Icon(Icons.info_outline),
                                ),
                              ),
                            ),
                          )),
                        ],
                      ),
                    ),
                    SizedBox(height: 5),
                    TextButton(
                      onPressed: () =>
                          launch(Uri.https("servers.joinmatrix.org")),
                      child: Text("See more homeservers..."),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

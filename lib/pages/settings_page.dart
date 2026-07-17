import "dart:io";
import "package:collection/collection.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/material.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:intl/intl.dart";
import "package:m3e_card_list/m3e_card_list.dart";
import "package:navigation_rail_m3e/navigation_rail_m3e.dart";
import "package:nexus/controllers/settings_controller.dart";
import "package:nexus/helpers/extensions/better_when.dart";
import "package:nexus/helpers/extensions/show_about_dialog.dart";
import "package:nexus/models/setting.dart";
import "package:nexus/models/settings.dart";
import "package:nexus/models/settings_category.dart";
import "package:nexus/widgets/divider_text.dart";
import "package:nexus/widgets/highlight_wrapper.dart";
import "package:nexus/widgets/settings/dialog_list_tile.dart";
import "package:super_sliver_list/super_sliver_list.dart";
import "package:nexus/main.dart";

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => LayoutBuilder(
    builder: (_, constraints) => HookBuilder(
      builder: (context) {
        IMap<String, IList<SettingsCategory>> buildCategories(
          Settings settings,
        ) => .new({
          "General": .new([
            .new(
              title: "Appearance",
              icon: Icons.brush,
              settings: .new([
                Setting(
                  title: "Theme",
                  description:
                      "Toggle between Light Mode, Dark Mode, and System themes.",
                  icon: Icons.contrast,
                  builder: (title, description, icon) =>
                      DialogListTile<ThemeMode>(
                        icon: Icon(icon),
                        title: title,
                        subtitle: Text(description),
                        initialValue: settings.theme,
                        options: ThemeMode.values,
                        getName: (option) =>
                            toBeginningOfSentenceCase(option.name),
                        onChanged: (value) => ref
                            .watch(SettingsController.provider.notifier)
                            .set(settings.copyWith(theme: value))
                            .onError(showError),
                      ),
                ),
                Setting(
                  title: "Use Dynamic Theme",
                  icon: Icons.palette,
                  description:
                      "Toggle on or off Dynamic Theme. Only available on Android, Linux, Windows, or MacOS.",
                  builder: (title, description, icon) => SwitchListTile(
                    title: Text(title),
                    subtitle: Text(description),
                    secondary: Icon(icon),
                    value: settings.useDynamicTheming,
                    onChanged:
                        (Platform.isAndroid ||
                            Platform.isLinux ||
                            Platform.isMacOS ||
                            Platform.isWindows)
                        ? (value) => ref
                              .watch(SettingsController.provider.notifier)
                              .set(settings.copyWith(useDynamicTheming: value))
                              .onError(showError)
                        : null,
                  ),
                ),
              ]),
            ),
            .new(
              title: "Behavior",
              icon: Icons.psychology,
              settings: .new([
                Setting(
                  title: "Linux Mobile Mode",
                  description:
                      "Enables some fixes for Linux mobile, e.g. disabling dragging appbar for moving window.",
                  icon: Icons.construction,
                  builder: (title, description, icon) => SwitchListTile(
                    title: Text(title),
                    subtitle: Text(description),
                    secondary: Icon(icon),
                    value: settings.linuxMobileMode,
                    onChanged: Platform.isLinux
                        ? (value) => ref
                              .watch(SettingsController.provider.notifier)
                              .set(settings.copyWith(linuxMobileMode: value))
                              .onError(showError)
                        : null,
                  ),
                ),
              ]),
            ),
          ]),
        });

        final categoriesArePages = constraints.maxWidth < 550;

        final selected = useState(0);

        final highlightedMatch = useState<(int, int)?>(null);
        final listController = useRef(ListController());
        final scrollController = useScrollController();

        final searchBar = SearchAnchor.bar(
          barHintText: "Search...",
          suggestionsBuilder: (context, controller) {
            final categories = buildCategories(Settings());
            final query = controller.text.toLowerCase();

            final matches = categories.values
                .expand((categoryList) => categoryList.asMap().entries)
                .expand(
                  (categoryEntry) => categoryEntry.value.settings
                      .asMap()
                      .entries
                      .where(
                        (settingEntry) =>
                            settingEntry.value.title.toLowerCase().contains(
                              query,
                            ) ||
                            settingEntry.value.description
                                .toLowerCase()
                                .contains(query),
                      )
                      .map(
                        (settingEntry) => (
                          (categoryEntry.key, settingEntry.key),
                          settingEntry.value,
                        ),
                      ),
                )
                .toIList();

            return matches.map(
              (match) => ListTile(
                onTap: () async {
                  if (context.mounted) Navigator.of(context).pop();
                  if (categoriesArePages) {
                    // Navigator.of(context).push(route);
                  } else {
                    selected.value = match.$1.$1;
                    listController.value.animateToItem(
                      index: match.$1.$2,
                      scrollController: scrollController,
                      alignment: 0.5,
                      duration: (_) => .new(milliseconds: 700),
                      curve: (_) => Curves.easeInOut,
                    );
                    highlightedMatch.value = match.$1;
                    await Future.delayed(.new(seconds: 1), () {
                      if (highlightedMatch.value == match.$1) {
                        highlightedMatch.value = null;
                      }
                    });
                  }
                },
                leading: Icon(match.$2.icon),
                title: Text(match.$2.title),
                subtitle: Text(match.$2.description),
              ),
            );
          },
        );

        final settingsContent = Scaffold(
          appBar: AppBar(
            title: Text("Settings"),
            actionsPadding: .symmetric(horizontal: 12),
            actions: [
              IconButton(
                onPressed: () => context.showAboutDialog(ref),
                icon: Icon(Icons.info_outline),
              ),
            ],
          ),
          body: ref
              .watch(SettingsController.provider)
              .betterWhen(
                data: (settings) => categoriesArePages
                    ? CustomScrollView(
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.all(12).copyWith(bottom: 8),
                              child: searchBar,
                            ),
                          ),
                          ...buildCategories(settings)
                              .mapTo(
                                (categoryGroup, categories) => [
                                  SliverToBoxAdapter(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ).copyWith(bottom: 4),
                                      child: DividerText(categoryGroup),
                                    ),
                                  ),
                                  SliverM3ECardList(
                                    padding: .symmetric(
                                      horizontal: 4,
                                      vertical: 8,
                                    ),
                                    margin: .symmetric(horizontal: 12),
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primaryContainer,
                                    itemCount: categories.length,
                                    onTap: (index) => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => Scaffold(
                                          appBar: AppBar(
                                            title: Text(
                                              categories[index].title,
                                            ),
                                          ),
                                          body: Consumer(
                                            builder: (context, ref, _) => ref
                                                .watch(
                                                  SettingsController.provider,
                                                )
                                                .betterWhen(
                                                  data: (settings) => SuperListView(
                                                    padding: .symmetric(
                                                      vertical: 12,
                                                      horizontal: 8,
                                                    ),
                                                    children: buildCategories(settings)
                                                        .values
                                                        .flattenedToList[selected
                                                            .value]
                                                        .settings
                                                        .map(
                                                          (setting) => Padding(
                                                            padding: .only(
                                                              bottom: 4,
                                                            ),
                                                            child: setting.builder(
                                                              setting.title,
                                                              setting
                                                                  .description,
                                                              setting.icon,
                                                            ),
                                                          ),
                                                        )
                                                        .toList(),
                                                  ),
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    itemBuilder: (context, index) => ListTile(
                                      leading: Icon(categories[index].icon),
                                      title: Text(categories[index].title),
                                    ),
                                  ),
                                ],
                              )
                              .flattened,
                        ],
                      )
                    : Row(
                        children: [
                          NavigationRailM3E(
                            type: .alwaysExpand,
                            trailing: searchBar,
                            scrollable: true,
                            sections: buildCategories(settings)
                                .mapTo(
                                  (categoryGroup, categories) =>
                                      NavigationRailM3ESection(
                                        header: DividerText(categoryGroup),
                                        destinations: categories
                                            .map(
                                              (category) =>
                                                  NavigationRailM3EDestination(
                                                    icon: Icon(category.icon),
                                                    label: category.title,
                                                  ),
                                            )
                                            .toList(),
                                      ),
                                )
                                .toList(),
                            selectedIndex: selected.value,
                            onDestinationSelected: (value) =>
                                selected.value = value,
                          ),
                          VerticalDivider(),
                          Expanded(
                            child: SuperListView(
                              listController: listController.value,
                              controller: scrollController,
                              padding: .symmetric(vertical: 12),
                              children: buildCategories(settings)
                                  .values
                                  .flattenedToList[selected.value]
                                  .settings
                                  .mapIndexed(
                                    (index, setting) => Padding(
                                      padding: .only(bottom: 4),
                                      child: HighlightWrapper(
                                        setting.builder(
                                          setting.title,
                                          setting.description,
                                          setting.icon,
                                        ),
                                        isHighlighted:
                                            highlightedMatch.value ==
                                            (selected.value, index),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ],
                      ),
              ),
        );

        return constraints.maxWidth < 650
            ? settingsContent
            : Dialog(
                constraints: .loose(Size(900, 600)),
                child: ClipRRect(
                  borderRadius: BorderRadiusGeometry.circular(12),
                  child: settingsContent,
                ),
              );
      },
    ),
  );
}

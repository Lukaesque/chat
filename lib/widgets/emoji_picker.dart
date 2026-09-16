import "dart:async";

import "package:collection/collection.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:nexus/controllers/emoji.dart";
import "package:nexus/helpers/extensions/better_when.dart";
import "package:nexus/models/emoji_category.dart";
import "package:nexus/widgets/divider_text.dart";
import "package:super_sliver_list/super_sliver_list.dart";

final class const EmojiPicker({
  final IList<EmojiCategory> prependCategories = const IList.empty(),
  final IList<EmojiCategory> appendCategories = const IList.empty(),
  required final FutureOr<void> Function(String value) onSelection,
  final bool allowFreeText = false,
  super.key,
}) extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = useState<int?>(null);
    final search = useState("");

    final scrollController = useScrollController();
    final listController = useMemoized(ListController.new);

    final categoryScrollController = useScrollController();
    final categoryListController = useMemoized(ListController.new);

    useEffect(() {
      void onChange() {
        final range = listController.visibleRange;
        if (range != null) {
          final firstVisible = range.$1;
          if (selectedCategory.value != firstVisible) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              selectedCategory.value = firstVisible;
              categoryListController.animateToItem(
                index: firstVisible,
                scrollController: categoryScrollController,
                alignment: 0,
                duration: (_) => Duration(milliseconds: 300),
                curve: (_) => Curves.easeInOut,
              );
            });
          }
        }
      }

      listController.addListener(onChange);
      return () => listController.removeListener(onChange);
    }, [listController]);

    return Container(
      padding: .all(16),
      constraints: .loose(.new(500, 700)),
      child: ref
          .watch(EmojiController.provider)
          .betterWhen(
            data: (categories) {
              final combined = useMemoized(
                () => prependCategories
                    .addAll(categories)
                    .addAll(appendCategories),
              );

              return Column(
                spacing: 4,
                children: [
                  SearchBar(
                    hintText: "Search emoji",
                    leading: Icon(Icons.search),
                    onChanged: (value) => search.value = value,
                    trailing: [
                      if (allowFreeText)
                        IconButton(
                          onPressed: search.value.isEmpty
                              ? null
                              : () async {
                                  Navigator.of(context).pop();

                                  await onSelection(search.value);
                                },
                          icon: Icon(Icons.send),
                        ),
                    ],
                  ),
                  SizedBox(
                    height: 48,
                    child: SuperListView(
                      scrollDirection: .horizontal,
                      controller: categoryScrollController,
                      listController: categoryListController,
                      children: combined
                          .mapIndexed(
                            (index, category) => Padding(
                              padding: .symmetric(horizontal: 4),
                              child: FilterChip(
                                label: Text(category.name),
                                avatar: category.icon,
                                selected: selectedCategory.value == index,
                                showCheckmark: false,
                                onSelected: (_) {
                                  selectedCategory.value = index;

                                  listController.animateToItem(
                                    index: index,
                                    scrollController: scrollController,
                                    curve: (_) => Curves.easeInOut,
                                    duration: (_) =>
                                        Duration(milliseconds: 300),
                                    alignment: 0,
                                  );
                                },
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  Expanded(
                    child: SuperListView.builder(
                      listController: listController,
                      controller: scrollController,
                      itemCount: combined.length,
                      itemBuilder: (context, index) {
                        final category = combined[index];
                        final emojis = search.value.isEmpty
                            ? category.emojis
                            : category.emojis
                                  .where(
                                    (emoji) =>
                                        emoji.aliases.join().contains(
                                          search.value,
                                        ) ||
                                        emoji.description.contains(
                                          search.value,
                                        ) ||
                                        emoji.tags.join().contains(
                                          search.value,
                                        ),
                                  )
                                  .toIList();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DividerText(category.name),
                            GridView.builder(
                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 56,
                                    mainAxisExtent: 56,
                                  ),
                              itemCount: emojis.length,
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) {
                                final emoji = emojis[index];

                                return IconButton(
                                  padding: EdgeInsets.zero,
                                  onPressed: () async {
                                    Navigator.of(context).pop();
                                    await onSelection(emoji.value);
                                  },
                                  icon: SizedBox.square(
                                    dimension: 36,
                                    child: FittedBox(child: emoji.widget),
                                  ),
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
    );
  }
}

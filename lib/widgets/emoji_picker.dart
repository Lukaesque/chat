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
  final IList<EmojiCategory> extraCategories = const IList.empty(),
  super.key,
}) extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => Container(
    padding: .symmetric(horizontal: 16),
    constraints: .loose(.new(500, 700)),
    child: ref
        .watch(EmojiController.provider)
        .betterWhen(
          data: (categories) {
            final combined = categories.addAll(extraCategories);

            return HookBuilder(
              builder: (context) {
                final selectedCategory = useState<int?>(null);
                final scrollController = useScrollController();
                final listController = useMemoized(ListController.new);

                useEffect(() {
                  void onChange() {
                    final range = listController.visibleRange;
                    if (range != null) {
                      final firstVisible = range.$1;
                      if (selectedCategory.value != firstVisible) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          selectedCategory.value = firstVisible;
                        });
                      }
                    }
                  }

                  listController.addListener(onChange);
                  return () => listController.removeListener(onChange);
                }, [listController]);

                return Column(
                  spacing: 4,
                  children: [
                    SearchAnchor.bar(
                      barHintText: "Search emoji",
                      suggestionsBuilder: (context, controller) {
                        return [];
                      },
                    ),
                    SizedBox(
                      height: 48,
                      child: ListView(
                        scrollDirection: .horizontal,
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

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              DividerText(category.name),
                              DefaultTextStyle(
                                style: TextStyle(fontSize: 24),
                                child: GridView(
                                  gridDelegate:
                                      const SliverGridDelegateWithMaxCrossAxisExtent(
                                        maxCrossAxisExtent: 52,
                                        mainAxisExtent: 52,
                                      ),
                                  children: category.emojis
                                      .map(
                                        (emoji) => IconButton(
                                          onPressed: () {},
                                          icon: emoji.widget,
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
  );
}

import "package:cross_cache/cross_cache.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:nexus/controllers/cross_cache_controller.dart";
import "package:nexus/controllers/url_preview_controller.dart";
import "package:nexus/helpers/extensions/better_when.dart";
import "package:nexus/helpers/extensions/get_headers.dart";
import "package:nexus/helpers/launch_helper.dart";

class LinkPreview extends ConsumerWidget {
  final String link;
  const LinkPreview(this.link, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(UrlPreviewController.provider(link))
      .betterWhen(
        data: (preview) => preview == null
            ? SizedBox.shrink()
            : InkWell(
                onTap: () =>
                    ref.watch(LaunchHelper.provider).launchUrl(Uri.parse(link)),
                child: Card(
                  child: Column(
                    children: [
                      if (preview.title != null)
                        Text(
                          preview.title!,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      if (preview.description != null)
                        Text(preview.description!),
                      if (preview.imageUrl != null)
                        Image(
                          errorBuilder: (_, _, _) => SizedBox.shrink(),
                          width: preview.width,
                          height: preview.height,
                          image: CachedNetworkImage(
                            preview.imageUrl!,
                            ref.watch(CrossCacheController.provider),
                            headers: ref.headers,
                          ),
                          fit: BoxFit.cover,
                        ),
                    ],
                  ),
                  // text: link,
                  // backgroundColor: isSentByMe
                  //     ? colorScheme.inversePrimary
                  //     : colorScheme.surfaceContainerLow,
                  // outsidePadding: EdgeInsets.only(top: 4),
                  // insidePadding: EdgeInsets.symmetric(
                  //   vertical: 8,
                  //   horizontal: 16,
                  // ),
                  // linkPreviewData: preview,
                  // onLinkPreviewDataFetched: (_) => null,
                ),
              ),
      );
}

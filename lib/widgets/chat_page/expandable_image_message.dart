import "package:cross_cache/cross_cache.dart";
import "package:flutter/material.dart";
import "package:flutter_blurhash/flutter_blurhash.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:nexus/controllers/cross_cache_controller.dart";
import "package:nexus/helpers/extensions/get_headers.dart";
import "package:nexus/widgets/chat_page/expandable_image.dart";
import "package:nexus/widgets/loading.dart";

class ExpandableImageMessage extends ConsumerWidget {
  final String url;
  final double? width;
  final double? height;
  final String? blurHash;

  const ExpandableImageMessage(
    this.url, {
    this.width,
    this.height,
    this.blurHash,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) => ExpandableImage(
    url,
    child: ClipRRect(
      borderRadius: BorderRadius.all(Radius.circular(8)),
      child: Image(
        image: CachedNetworkImage(
          url,
          ref.watch(CrossCacheController.provider),
          headers: ref.headers,
        ),
        width: width,
        height: height,
        loadingBuilder: (context, child, loadingProgress) =>
            blurHash == null ? Loading() : BlurHash(hash: blurHash!),
        errorBuilder: (context, error, stackTrace) => Center(
          child: Text(
            "Image Failed to Load",
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      ),
    ),
  );
}

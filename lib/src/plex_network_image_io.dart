import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Loads a network image with disk caching on IO platforms.
class PlexNetworkImage extends StatelessWidget {
  const PlexNetworkImage({
    super.key,
    required this.imageUrl,
    this.progressIndicatorBuilder,
    this.errorWidget,
  });

  final String imageUrl;
  final Widget Function(
    BuildContext context,
    String url,
    DownloadProgress progress,
  )?
  progressIndicatorBuilder;
  final Widget Function(BuildContext context, String url, Object error)?
  errorWidget;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      progressIndicatorBuilder: progressIndicatorBuilder,
      errorWidget: errorWidget,
    );
  }
}

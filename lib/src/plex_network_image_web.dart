import 'package:material_ui/material_ui.dart';

/// Progress payload matching the IO cache manager shape used by Plex avatars.
class DownloadProgress {
  const DownloadProgress(this.originalUrl, this.totalSize, this.downloaded);

  final String originalUrl;
  final int? totalSize;
  final int downloaded;

  double? get progress => totalSize == null ? null : downloaded / totalSize!;
}

/// Loads a network image with [Image.network] on web and WASM.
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
    return Image.network(
      imageUrl,
      loadingBuilder:
          (
            BuildContext context,
            Widget child,
            ImageChunkEvent? loadingProgress,
          ) {
            if (loadingProgress == null) {
              return child;
            }
            final DownloadProgress progress = DownloadProgress(
              imageUrl,
              loadingProgress.expectedTotalBytes,
              loadingProgress.cumulativeBytesLoaded,
            );
            return progressIndicatorBuilder?.call(
                  context,
                  imageUrl,
                  progress,
                ) ??
                child;
          },
      errorBuilder:
          (BuildContext context, Object error, StackTrace? stackTrace) {
            return errorWidget?.call(context, imageUrl, error) ??
                const SizedBox.shrink();
          },
    );
  }
}

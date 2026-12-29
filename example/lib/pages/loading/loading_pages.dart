import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_widgets/loading/plex_loader_v1.dart';
import 'package:plex/plex_widgets/loading/plex_loader_v2.dart';
import 'package:plex/plex_widgets/plex_shimmer.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class LoaderV1Page extends StatelessWidget {
  const LoaderV1Page({super.key});

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens colors = PlexThemeData.of(context).colors;
    return GalleryPage(
      title: 'PlexLoaderV1',
      description: 'Three-arc spinner used by older loading overlays.',
      group: 'Loading',
      children: <Widget>[
        DemoSection(
          title: 'Default and branded',
          child: VariantRow(
            children: <Widget>[
              const PlexLoaderV1(),
              PlexLoaderV1(
                color1: colors.brandPrimary,
                color2: colors.statusInfo,
                color3: colors.statusSuccess,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class LoaderV2Page extends StatelessWidget {
  const LoaderV2Page({super.key});

  @override
  Widget build(BuildContext context) {
    return const GalleryPage(
      title: 'PlexLoaderV2',
      description: 'Lottie loader used by PlexScreen overlays.',
      group: 'Loading',
      children: <Widget>[
        DemoSection(
          title: 'Default',
          child: Center(child: PlexLoaderV2()),
        ),
      ],
    );
  }
}

class ShimmerPage extends StatelessWidget {
  const ShimmerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens colors = PlexThemeData.of(context).colors;
    Widget block() {
      return Container(
        height: 16,
        decoration: BoxDecoration(
          color: colors.surfaceSunken,
          borderRadius: BorderRadius.circular(8),
        ),
      );
    }

    return GalleryPage(
      title: 'PlexShimmer',
      description: 'Loading placeholder shimmer in four directions.',
      group: 'Loading',
      children: <Widget>[
        for (final PlexShimmerDirection direction
            in PlexShimmerDirection.values)
          DemoSection(
            title: direction.name,
            child: PlexShimmer(
              direction: direction,
              child: Column(
                children: <Widget>[block(), const SizedBox(height: 8), block()],
              ),
            ),
          ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_utils/plex_dimensions.dart';
import 'package:plex/plex_widgets/plex_backgrounds/plex_background.dart';
import 'package:plex/plex_widgets/plex_card.dart';
import 'package:plex/plex_widgets/plex_card_glass.dart';
import 'package:plex_app/pages/foundations/typography_page.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class CardPage extends StatelessWidget {
  const CardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexCard',
      description: 'Material card with tap, padding, border, and elevation.',
      group: 'Layout',
      children: <Widget>[
        DemoSection(
          title: 'Default and outlined',
          child: Column(
            children: <Widget>[
              PlexCard(onTap: () {}, child: const Text('Tappable card')),
              PlexCard(
                elevation: 0,
                borderWidth: 1,
                child: const Text('Outlined card'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class GlassCardPage extends StatelessWidget {
  const GlassCardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexCardGlassEffect',
      description: 'Frosted glass card used on login and dashboard chrome.',
      group: 'Layout',
      children: const <Widget>[
        DemoSection(
          title: 'Glass surface',
          child: PlexCardGlassEffect(
            child: Padding(
              padding: EdgeInsets.all(PlexDim.medium),
              child: Text('Glass card content'),
            ),
          ),
        ),
      ],
    );
  }
}

class BackgroundPage extends StatelessWidget {
  const BackgroundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens colors = PlexThemeData.of(context).colors;
    return GalleryPage(
      title: 'PlexBackground',
      description:
          'Decorative neoGlass background used by login and dashboard.',
      group: 'Layout',
      children: <Widget>[
        DemoSection(
          title: 'neoGlass',
          child: SizedBox(
            height: 220,
            child: PlexBackground(
              type: PlexBackgroundType.neoGlass,
              child: Center(
                child: Text(
                  'Background content',
                  style: TextStyle(color: colors.textPrimary),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SpacingSpecimensPage extends StatelessWidget {
  const SpacingSpecimensPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const TypographySpacingPage();
  }
}

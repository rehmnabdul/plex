import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class ColorTokensPage extends StatelessWidget {
  const ColorTokensPage({super.key});

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens colors = PlexThemeData.of(context).colors;
    return GalleryPage(
      title: 'Color tokens',
      description: 'Semantic surfaces, text, brand, border, and status colors from PlexThemeData.',
      group: 'Foundations',
      children: <Widget>[
        DemoSection(
          title: 'Surfaces',
          child: VariantRow(
            children: <Widget>[
              TokenSwatch(label: 'Page', color: colors.surfacePage),
              TokenSwatch(label: 'Card', color: colors.surfaceCard),
              TokenSwatch(label: 'Sunken', color: colors.surfaceSunken),
              TokenSwatch(label: 'Hover', color: colors.surfaceHover),
              TokenSwatch(label: 'Inverse', color: colors.surfaceInverse),
              TokenSwatch(label: 'Brand', color: colors.surfaceBrand),
            ],
          ),
        ),
        DemoSection(
          title: 'Text',
          child: VariantRow(
            children: <Widget>[
              TokenSwatch(label: 'Primary', color: colors.textPrimary),
              TokenSwatch(label: 'Secondary', color: colors.textSecondary),
              TokenSwatch(label: 'Muted', color: colors.textMuted),
              TokenSwatch(label: 'Disabled', color: colors.textDisabled),
              TokenSwatch(label: 'Link', color: colors.textLink),
              TokenSwatch(label: 'Brand', color: colors.textBrand),
            ],
          ),
        ),
        DemoSection(
          title: 'Brand and borders',
          child: VariantRow(
            children: <Widget>[
              TokenSwatch(label: 'Primary', color: colors.brandPrimary),
              TokenSwatch(label: 'Hover', color: colors.brandPrimaryHover),
              TokenSwatch(label: 'Active', color: colors.brandPrimaryActive),
              TokenSwatch(label: 'Subtle', color: colors.borderSubtle),
              TokenSwatch(label: 'Default', color: colors.borderDefault),
              TokenSwatch(label: 'Strong', color: colors.borderStrong),
              TokenSwatch(label: 'Focus', color: colors.borderFocus),
            ],
          ),
        ),
        DemoSection(
          title: 'Status',
          child: VariantRow(
            children: <Widget>[
              TokenSwatch(label: 'Success', color: colors.statusSuccess),
              TokenSwatch(label: 'Info', color: colors.statusInfo),
              TokenSwatch(label: 'Warning', color: colors.statusWarning),
              TokenSwatch(label: 'Danger', color: colors.statusDanger),
            ],
          ),
        ),
      ],
    );
  }
}

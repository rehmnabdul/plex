import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_utils/plex_dimensions.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class TypographySpacingPage extends StatelessWidget {
  const TypographySpacingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens colors = PlexThemeData.of(context).colors;
    return GalleryPage(
      title: 'Typography and spacing',
      description: 'PlexFontSize, PlexDim, and PlexRadius specimens.',
      group: 'Foundations',
      children: <Widget>[
        DemoSection(
          title: 'Type scale',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const <Widget>[
              Text(
                'Display',
                style: TextStyle(fontSize: PlexFontSize.displaySmall),
              ),
              Text('Title', style: TextStyle(fontSize: PlexFontSize.title)),
              Text(
                'Body large',
                style: TextStyle(fontSize: PlexFontSize.bodyLarge),
              ),
              Text('Body', style: TextStyle(fontSize: PlexFontSize.body)),
              Text('Caption', style: TextStyle(fontSize: PlexFontSize.caption)),
            ],
          ),
        ),
        DemoSection(
          title: 'Spacing',
          child: Column(
            children: <Widget>[
              _bar(context, 'small', PlexDim.small, colors.brandPrimary),
              _bar(context, 'medium', PlexDim.medium, colors.brandPrimary),
              _bar(context, 'large', PlexDim.large, colors.brandPrimary),
              _bar(
                context,
                'extraLarge',
                PlexDim.extraLarge,
                colors.brandPrimary,
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Radius',
          child: VariantRow(
            children: <Widget>[
              _radius(colors, 'xs', PlexRadius.xs),
              _radius(colors, 'sm', PlexRadius.sm),
              _radius(colors, 'md', PlexRadius.md),
              _radius(colors, 'lg', PlexRadius.lg),
              _radius(colors, 'xl', PlexRadius.xl),
              _radius(colors, 'pill', PlexRadius.pill),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bar(BuildContext context, String label, double size, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PlexDim.small),
      child: Row(
        children: <Widget>[
          SizedBox(width: 96, child: Text(label)),
          Container(width: size * 4, height: size, color: color),
        ],
      ),
    );
  }

  Widget _radius(PlexColorTokens colors, String label, double radius) {
    return Column(
      children: <Widget>[
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: colors.surfaceSunken,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: colors.borderDefault),
          ),
        ),
        const SizedBox(height: PlexDim.smallest),
        Text(label),
      ],
    );
  }
}

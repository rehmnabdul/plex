import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_utils/plex_dimensions.dart';
import 'package:plex/plex_utils/plex_material.dart';
import 'package:plex/plex_widgets/plex_card.dart';
import 'package:plex_app/app/gallery_nav.dart';

class GalleryPage extends StatelessWidget {
  const GalleryPage({
    super.key,
    required this.title,
    required this.description,
    required this.group,
    required this.children,
  });

  final String title;
  final String description;
  final String group;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens colors = PlexThemeData.of(context).colors;
    return ColoredBox(
      color: colors.surfacePage,
      child: ListView(
        padding: const EdgeInsets.all(PlexDim.medium),
        children: <Widget>[
          Text(
            group.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: colors.textMuted, letterSpacing: 0.8),
          ),
          const SizedBox(height: PlexDim.smallest),
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: PlexDim.small),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: PlexDim.medium),
          ...children,
        ],
      ),
    );
  }
}

class DemoSection extends StatelessWidget {
  const DemoSection({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens colors = PlexThemeData.of(context).colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: PlexDim.medium),
      child: PlexCard(
        color: colors.surfaceCard,
        elevation: 0,
        borderWidth: 1,
        borderColor: colors.borderSubtle,
        padding: const EdgeInsets.all(PlexDim.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (subtitle != null) ...<Widget>[
              const SizedBox(height: PlexDim.smallest),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.textMuted),
              ),
            ],
            const SizedBox(height: PlexDim.medium),
            child,
          ],
        ),
      ),
    );
  }
}

class DemoPreview extends StatelessWidget {
  const DemoPreview({super.key, required this.child, this.height});

  final Widget child;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens colors = PlexThemeData.of(context).colors;
    return Container(
      height: height,
      padding: const EdgeInsets.all(PlexDim.medium),
      decoration: BoxDecoration(
        color: colors.surfaceSunken,
        borderRadius: BorderRadius.circular(PlexRadius.md),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: child,
    );
  }
}

class VariantRow extends StatelessWidget {
  const VariantRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: PlexDim.small,
      runSpacing: PlexDim.small,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
  }
}

class TokenSwatch extends StatelessWidget {
  const TokenSwatch({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens colors = PlexThemeData.of(context).colors;
    return SizedBox(
      width: 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(PlexRadius.sm),
              border: Border.all(color: colors.borderDefault),
            ),
          ),
          const SizedBox(height: PlexDim.smallest),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}

class GalleryGroupTile extends StatelessWidget {
  const GalleryGroupTile({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.count,
    required this.route,
  });

  final IconData icon;
  final String title;
  final String description;
  final int count;
  final String route;

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens colors = PlexThemeData.of(context).colors;
    return PlexCard(
      onTap: () => openGalleryRoute(route),
      color: colors.surfaceCard,
      elevation: 0,
      borderWidth: 1,
      borderColor: colors.borderSubtle,
      padding: const EdgeInsets.all(PlexDim.medium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: colors.brandPrimary),
          const SizedBox(height: PlexDim.small),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: PlexDim.smallest),
          Text(
            description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colors.textSecondary),
          ),
          const Spacer(),
          Text(
            '$count pages',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: colors.textMuted),
          ),
        ],
      ),
    );
  }
}

int galleryGridCount(BuildContext context) {
  final double width = MediaQuery.sizeOf(context).width;
  if (width >= largeWidthBreakpoint) return 3;
  if (width >= narrowScreenWidthThreshold) return 2;
  return 1;
}

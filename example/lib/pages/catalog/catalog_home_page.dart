import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_utils/plex_dimensions.dart';
import 'package:plex/plex_widgets/plex_card_glass.dart';
import 'package:plex/plex_widgets/plex_form_field_widgets.dart';
import 'package:plex_app/app/gallery_nav.dart';
import 'package:plex_app/app/gallery_routes.dart';
import 'package:plex_app/theme/gallery_theme_controller.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class CatalogHomePage extends StatefulWidget {
  const CatalogHomePage({super.key});

  @override
  State<CatalogHomePage> createState() => _CatalogHomePageState();
}

class _CatalogHomePageState extends State<CatalogHomePage> {
  final TextEditingController _search = TextEditingController();
  final GalleryThemeController _theme = const GalleryThemeController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens colors = PlexThemeData.of(context).colors;
    final String query = _search.text.trim().toLowerCase();
    final List<GalleryDestination> matches = GalleryRoutes.destinations
        .where((GalleryDestination d) => d.matches(query))
        .toList();
    final List<GalleryGroup> groups = GalleryRoutes.groups;

    return ColoredBox(
      color: colors.surfacePage,
      child: ListView(
        padding: const EdgeInsets.all(PlexDim.medium),
        children: <Widget>[
          PlexCardGlassEffect(
            child: Padding(
              padding: const EdgeInsets.all(PlexDim.largeMinus),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Plex Gallery',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: PlexDim.small),
                  Text(
                    'Enterprise Flutter widgets, grouped by purpose. Current preset: ${_theme.activePreset?.name ?? _theme.presetId ?? 'Custom'} · ${_theme.brightness.name}',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: PlexDim.medium),
                  Wrap(
                    spacing: PlexDim.small,
                    runSpacing: PlexDim.small,
                    children: <Widget>[
                      for (final PlexThemePreset preset in _theme.presets)
                        ChoiceChip(
                          selected: _theme.presetId == preset.id,
                          label: Text(preset.name),
                          avatar: CircleAvatar(backgroundColor: preset.seed),
                          onSelected: (_) async {
                            await _theme.setPreset(preset.id);
                            if (mounted) setState(() {});
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: PlexDim.medium),
          PlexFormFieldInput(
            properties: const PlexFormFieldGeneric(
              title: 'Search widgets',
              helperText: 'Filter by name, group, or description',
            ),
            inputController: _search,
            prefixIcon: const Icon(Icons.search),
            inputOnChange: (_) => setState(() {}),
          ),
          const SizedBox(height: PlexDim.medium),
          if (query.isNotEmpty) ...<Widget>[
            Text(
              '${matches.length} matches',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: PlexDim.small),
            for (final GalleryDestination destination in matches)
              ListTile(
                leading: Icon(destination.icon, color: colors.brandPrimary),
                title: Text(destination.title),
                subtitle: Text(destination.group),
                onTap: () => openGalleryRoute(destination.route),
              ),
          ] else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: groups.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: galleryGridCount(context),
                mainAxisSpacing: PlexDim.medium,
                crossAxisSpacing: PlexDim.medium,
                childAspectRatio: 1.35,
              ),
              itemBuilder: (BuildContext context, int index) {
                final GalleryGroup group = groups[index];
                return GalleryGroupTile(
                  icon: group.icon,
                  title: group.title,
                  description: group.description,
                  count: group.pageCount,
                  route: group.route,
                );
              },
            ),
        ],
      ),
    );
  }
}

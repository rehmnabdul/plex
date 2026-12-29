import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_utils/plex_dimensions.dart';
import 'package:plex/plex_widgets/plex_card.dart';
import 'package:plex_app/app/gallery_nav.dart';
import 'package:plex_app/app/gallery_routes.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class GroupOverviewPage extends StatelessWidget {
  const GroupOverviewPage({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context) {
    final GalleryGroup group = GalleryRoutes.groupById(groupId);
    final List<GalleryDestination> pages = GalleryRoutes.pagesForGroup(groupId);
    final PlexColorTokens colors = PlexThemeData.of(context).colors;

    return GalleryPage(
      title: group.title,
      description: group.description,
      group: 'Group',
      children: <Widget>[
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: pages.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: galleryGridCount(context),
            mainAxisSpacing: PlexDim.medium,
            crossAxisSpacing: PlexDim.medium,
            childAspectRatio: 1.5,
          ),
          itemBuilder: (BuildContext context, int index) {
            final GalleryDestination page = pages[index];
            return PlexCard(
              onTap: () => openGalleryRoute(page.route),
              color: colors.surfaceCard,
              elevation: 0,
              borderWidth: 1,
              borderColor: colors.borderSubtle,
              padding: const EdgeInsets.all(PlexDim.medium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(page.icon, color: colors.brandPrimary),
                  const SizedBox(height: PlexDim.small),
                  Text(
                    page.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: PlexDim.smallest),
                  Text(
                    page.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

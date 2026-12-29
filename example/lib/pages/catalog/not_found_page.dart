import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_utils/plex_dimensions.dart';
import 'package:plex/plex_widgets/plex_form_field_widgets.dart';
import 'package:plex_app/app/gallery_nav.dart';
import 'package:plex_app/app/gallery_routes.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class GalleryNotFoundPage extends StatelessWidget {
  const GalleryNotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'Page not found',
      description: 'That gallery route is not registered.',
      group: 'Catalog',
      children: <Widget>[
        DemoSection(
          title: 'Return to the catalog',
          child: PlexFormFieldButton(
            properties: const PlexFormFieldGeneric(title: 'Open catalog'),
            buttonClick: () => openGalleryRoute(GalleryRoutes.catalog),
          ),
        ),
        const SizedBox(height: PlexDim.small),
      ],
    );
  }
}

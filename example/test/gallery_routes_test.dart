import 'package:flutter_test/flutter_test.dart';
import 'package:plex_app/app/gallery_routes.dart';
import 'package:plex_app/app/gallery_user.dart';

void main() {
  test('catalog is the post-login landing route', () {
    final GalleryUser user = GalleryUser(
      email: 'gallery@plex.dev',
      userName: 'Gallery User',
    );
    expect(user.getInitialPath(), GalleryRoutes.catalog);
    expect(GalleryRoutes.catalog, '/catalog');
  });

  test('every destination route is unique and registered', () {
    final List<String> routes = GalleryRoutes.destinations
        .map((GalleryDestination d) => d.route)
        .toList();
    expect(routes.toSet(), hasLength(routes.length));
    expect(routes, contains(GalleryRoutes.catalog));
    expect(routes, contains(GalleryRoutes.themes));
    expect(routes, contains(GalleryRoutes.dataGrid));
    expect(routes, contains(GalleryRoutes.formFieldButton));
    expect(routes, contains(GalleryRoutes.inputWidget));
    expect(
      GalleryRoutes.dashboardScreens().map((r) => r.route),
      containsAll(routes),
    );
  });

  test('bottom-nav leading destinations match the gallery IA', () {
    final List<String> leading = GalleryRoutes.destinations
        .take(4)
        .map((GalleryDestination d) => d.route)
        .toList();
    expect(leading, <String>[
      GalleryRoutes.catalog,
      GalleryRoutes.themes,
      GalleryRoutes.inputs,
      GalleryRoutes.tables,
    ]);
  });
}

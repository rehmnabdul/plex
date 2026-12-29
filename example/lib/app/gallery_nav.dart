import 'package:plex/plex_package.dart';

void openGalleryRoute(String route) {
  final int index = PlexApp.app.dashboardConfig?.indexOfRoute(route) ?? -1;
  if (index >= 0) {
    PlexApp.app.dashboardConfig?.navigateOnDashboard(index);
  }
}

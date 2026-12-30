import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_di/plex_dependency_injection.dart';
import 'package:plex/plex_package.dart';
import 'package:plex/plex_utils/plex_messages.dart';
import 'package:plex/plex_utils/plex_routing.dart';
import 'package:plex/plex_widgets/plex_form_field_widgets.dart';
import 'package:plex_app/app/gallery_routes.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class DashboardChromePage extends StatelessWidget {
  const DashboardChromePage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'Dashboard chrome',
      description: 'The gallery itself is the dashboard demo: rail, drawer, bottom nav, page tabs, profile capsule, and loading overlay.',
      group: 'Shell',
      children: <Widget>[
        DemoSection(
          title: 'Try the shell',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Text(
                'Open the app bar profile capsule to change theme, density, brightness, and animations. On compact screens the first four destinations appear in the bottom bar. Internal pages open as dashboard tabs: side-menu clicks open or focus a tab, and each tab can be closed from the strip. External routes still open on the stack.',
              ),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(
                  title: 'Show dashboard loading',
                ),
                buttonClick: () {
                  PlexApp.app.showDashboardLoading();
                  Future<void>.delayed(const Duration(seconds: 1), () {
                    PlexApp.app.hideDashboardLoading();
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ExternalRoutePage extends StatelessWidget {
  const ExternalRoutePage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'External route',
      description:
          'Dashboard routes marked external open on the navigator stack.',
      group: 'Shell',
      children: <Widget>[
        DemoSection(
          title: 'Open stacked page',
          child: PlexFormFieldButton(
            properties: const PlexFormFieldGeneric(title: 'Open external demo'),
            buttonClick: () => Plex.toNamed(GalleryRoutes.externalDemo),
          ),
        ),
      ],
    );
  }
}

class ExternalDemoPage extends StatelessWidget {
  const ExternalDemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('External demo')),
      body: GalleryPage(
        title: 'Stacked screen',
        description: 'This page was pushed with Plex.toNamed.',
        group: 'Shell',
        children: <Widget>[
          DemoSection(
            title: 'Back',
            child: PlexFormFieldButton(
              properties: const PlexFormFieldGeneric(title: 'Close'),
              buttonClick: () => Plex.back(),
            ),
          ),
        ],
      ),
    );
  }
}

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'Notifications',
      description: 'PlexApp.setNotifications feeds the dashboard bell.',
      group: 'Shell',
      children: <Widget>[
        DemoSection(
          title: 'Seed notifications',
          child: PlexFormFieldButton(
            properties: const PlexFormFieldGeneric(title: 'Add notifications'),
            buttonClick: () {
              PlexApp.app.setNotifications(<PlexNotification>[
                PlexNotification('Export ready', 'Employees.csv is available'),
                PlexNotification('Sync complete', 'Directory refreshed'),
              ]);
              context.showMessage('Notifications updated');
            },
          ),
        ),
      ],
    );
  }
}

class PlatformDiPage extends StatelessWidget {
  const PlatformDiPage({super.key});

  @override
  Widget build(BuildContext context) {
    final String injected = fromPlex<String>(tag: 'gallery');
    return GalleryPage(
      title: 'Dependency injection',
      description: 'Looks up a tagged singleton registered at startup.',
      group: 'Shell',
      children: <Widget>[DemoSection(title: 'fromPlex', child: Text(injected))],
    );
  }
}

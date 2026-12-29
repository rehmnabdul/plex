import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_route.dart';
import 'package:plex/plex_utils/plex_dimensions.dart';
import 'package:plex/plex_widgets/plex_app_bar.dart';
import 'package:plex/plex_widgets/plex_highlight_widget.dart';
import 'package:plex/plex_widgets/plex_navigation_rail.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class AppBarPage extends StatelessWidget {
  const AppBarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexAppBar',
      description: 'PreferredSizeWidget replacement for Material AppBar.',
      group: 'Navigation',
      children: <Widget>[
        DemoSection(
          title: 'Preview',
          child: SizedBox(
            height: 72,
            child: PlexAppBar(
              title: const Text('Orders'),
              leading: const Icon(Icons.menu),
              actions: const <Widget>[
                Icon(Icons.search),
                SizedBox(width: PlexDim.small),
                Icon(Icons.more_vert),
                SizedBox(width: PlexDim.small),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class NavigationRailPage extends StatefulWidget {
  const NavigationRailPage({super.key});

  @override
  State<NavigationRailPage> createState() => _NavigationRailPageState();
}

class _NavigationRailPageState extends State<NavigationRailPage> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final List<PlexRoute> destinations = <PlexRoute>[
      PlexRoute(
        route: '/a',
        title: 'Overview',
        category: 'Main',
        logo: const Icon(Icons.dashboard_outlined),
        screen: (BuildContext context, {dynamic data}) => const SizedBox(),
      ),
      PlexRoute(
        route: '/b',
        title: 'Reports',
        category: 'Main',
        logo: const Icon(Icons.bar_chart),
        screen: (BuildContext context, {dynamic data}) => const SizedBox(),
      ),
    ];
    return GalleryPage(
      title: 'PlexNavigationRail',
      description: 'Standalone preview of the dashboard side rail.',
      group: 'Navigation',
      children: <Widget>[
        DemoSection(
          title: 'Rail',
          child: SizedBox(
            height: 280,
            child: PlexNavigationRail(
              extended: true,
              destinations: destinations,
              selectedDestination: _selected,
              onSelectDestination: (int index) {
                setState(() => _selected = index);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class HighlightWidgetPage extends StatelessWidget {
  const HighlightWidgetPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'PlexHighlightWidget',
      description: 'Corner badge overlay for selected or tagged children.',
      group: 'Navigation',
      children: <Widget>[
        DemoSection(
          title: 'Corners',
          child: VariantRow(
            children: <Widget>[
              for (final Alignment alignment in const <Alignment>[
                Alignment.topRight,
                Alignment.topLeft,
                Alignment.bottomLeft,
                Alignment.bottomRight,
              ])
                PlexHighlightWidget(
                  alignment: alignment,
                  child: const SizedBox(
                    width: 72,
                    height: 72,
                    child: Icon(Icons.inbox_outlined, size: 36),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

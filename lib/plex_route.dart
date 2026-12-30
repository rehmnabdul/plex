import 'package:material_ui/material_ui.dart';

///Plex route and side menu widget will use this clas instance to work properly
class PlexRoute {
  ///[route] will be use to move between screens
  String route;

  ///[title] will be use to display title od the screen in the app
  String title;
  String? shortTitle;

  ///[tag] will be used to show as a tag in navigation rail
  String? tag;
  String? tagDescription;
  Color? tagBgColor;
  Color? tagTextColor;

  ///This is the build method to build the screen user defined UI
  Widget Function(BuildContext context, {dynamic data}) screen;

  ///Optional [logo]
  Widget? logo;
  Widget? selectedLogo;

  ///Use this [category] to group the screen in drawer menu
  String category;

  ///Use this [rule] to group the screen in drawer menu
  String? rule;

  ///Use this [external] to navigate this screen on stack instead dashboard
  bool external;

  /// Optional base color for this route's dashboard tab when colorful tabs
  /// are enabled. When null, the tab bar uses a stable palette color.
  Color? color;

  ///Default constructor
  PlexRoute({
    required this.route,
    required this.title,
    required this.screen,
    this.external = false,
    this.logo,
    this.selectedLogo,
    this.category = "Menu",
    this.rule,
    this.shortTitle,
    this.tag,
    this.tagDescription,
    this.tagBgColor,
    this.tagTextColor,
    this.color,
  });
}

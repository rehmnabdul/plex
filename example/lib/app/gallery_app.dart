import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:plex/plex_di/plex_dependency_injection.dart';
import 'package:plex/plex_package.dart';
import 'package:plex/plex_route.dart';
import 'package:plex/plex_screens/plex_login_screen.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_widgets/plex_backgrounds/plex_background.dart';
import 'package:plex_app/app/gallery_routes.dart';
import 'package:plex_app/app/gallery_user.dart';
import 'package:plex_app/pages/catalog/not_found_page.dart';

Widget buildGalleryApp() {
  return PlexApp(
    themeFromColor: PlexThemePresets.cyan.seed,
    initialThemePresetId: PlexThemePresets.cyan.id,
    appInfo: PlexAppInfo(
      title: 'Plex Gallery',
      appLogo: Image.asset('assets/app.png'),
      appLogoDark: Image.asset('assets/app.png'),
      initialRoute: GalleryRoutes.catalog,
      versionCode: 1,
      versionName: 'v1.0.0',
    ),
    useAuthorization: true,
    onInitializationComplete: () async {
      PlexTheme.appTextTheme = GoogleFonts.outfitTextTheme();
    },
    loginConfig: PlexLoginConfig(
      useBackground: true,
      backgroundType: PlexBackgroundType.neoGlass,
      debugUsername: 'DebugUser',
      debugPassword: 'DebugPassword',
      username: 'User',
      password: 'Password',
      passwordMaxLength: 15,
      additionalWidgetsTop: (BuildContext context) => const Padding(
        padding: EdgeInsets.only(bottom: 8),
        child: Text(
          'Plex Gallery',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
      ),
      additionalWidgetsAboveLoginButton: (BuildContext context) => const Text(
        'Sign in to open the widget catalog. Any credentials work in this demo.',
        textAlign: TextAlign.center,
      ),
      additionalWidgetsBottom: (BuildContext context) => const Text(
        'Open the profile capsule after login to switch presets and appearance.',
        textAlign: TextAlign.center,
      ),
      onLogin: (BuildContext context, String email, String password) async {
        return GalleryUser(userName: 'Gallery User', email: email);
      },
      userFromJson: GalleryUser.fromJson,
    ),
    dashboardConfig: PlexDashboardConfig(
      useBackground: true,
      backgroundType: PlexBackgroundType.neoGlass,
      showThemeSwitch: true,
      showBrightnessSwitch: true,
      showThemePresetSwitch: true,
      showDensitySwitch: true,
      enableNotifications: true,
      showAnimationSwitch: true,
      enableDashboardTabs: true,
      dashboardScreens: GalleryRoutes.dashboardScreens(),
    ),
    pages: GalleryRoutes.stackedPages(),
    unknownRoute: PlexRoute(
      route: '/404',
      title: 'Not found',
      screen: (BuildContext context, {dynamic data}) =>
          const GalleryNotFoundPage(),
    ),
  );
}

void registerGalleryDependencies() {
  injectSingleton<String>('Plex Gallery DI ready', tag: 'gallery');
}

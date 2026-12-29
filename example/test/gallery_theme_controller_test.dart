import 'package:flutter_test/flutter_test.dart';
import 'package:plex/plex_sp.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex_app/theme/gallery_theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    PlexSp.instance.resetForTest();
    await PlexSp.instance.initialize();
  });

  test('preset switch updates stored id', () async {
    const GalleryThemeController controller = GalleryThemeController();
    await controller.setPreset('emerald');
    expect(controller.presetId, 'emerald');
    expect(PlexSp.instance.getString(PlexTheme.themePresetKey), 'emerald');
    expect(controller.seed, PlexThemePresets.emerald.seed);
  });
}

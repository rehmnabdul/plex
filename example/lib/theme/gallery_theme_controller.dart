import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_theme.dart';

/// Thin wrapper around [PlexTheme] runtime APIs used by the gallery.
class GalleryThemeController {
  const GalleryThemeController();

  List<PlexThemePreset> get presets => PlexTheme.themePresets;

  String? get presetId => PlexTheme.getThemePresetId();

  PlexThemePreset? get activePreset => PlexTheme.getActivePreset();

  Color get seed => PlexTheme.getActiveSeed();

  PlexDensity get density => PlexTheme.getDensity();

  ThemeMode get brightness => PlexTheme.getBrightnessMode();

  Future<void> setPreset(String id) => PlexTheme.setThemePreset(id);

  Future<void> setSeed(Color color) => PlexTheme.setSeedColor(color);

  Future<void> setDensity(PlexDensity density) => PlexTheme.setDensity(density);
}

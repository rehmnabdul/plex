import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_theme/plex_brand_config.dart';
import 'package:plex/plex_theme/plex_color_tokens.dart';

/// Named seed + brand overlay used by [PlexTheme] preset switching.
class PlexThemePreset {
  const PlexThemePreset({
    required this.id,
    required this.name,
    required this.seed,
    this.brand = const PlexBrandConfig(),
  });

  final String id;
  final String name;
  final Color seed;
  final PlexBrandConfig brand;
}

/// Built-in [PlexThemePreset] catalog and lookup helpers.
class PlexThemePresets {
  PlexThemePresets._();

  /// Sentinel id stored when the user picks a custom seed color.
  static const String customId = 'custom';

  static const PlexThemePreset plex = PlexThemePreset(
    id: 'plex',
    name: 'Plex',
    seed: plexDefaultSeedColor,
    brand: PlexBrandConfig(
      brandPrimary: plexDefaultSeedColor,
      success: Color(0xFF2E7D32),
      warning: Color(0xFFED6C02),
      danger: Color(0xFFD32F2F),
      info: Color(0xFF0277BD),
    ),
  );

  static const PlexThemePreset cyan = PlexThemePreset(
    id: 'cyan',
    name: 'Cyan',
    seed: Color(0xFF26A9E1),
    brand: PlexBrandConfig(
      brandPrimary: Color(0xFF26A9E1),
      success: Color(0xFF2E7D32),
      warning: Color(0xFFED6C02),
      danger: Color(0xFFD32F2F),
      info: Color(0xFF0288D1),
    ),
  );

  static const PlexThemePreset indigo = PlexThemePreset(
    id: 'indigo',
    name: 'Indigo',
    seed: Color(0xFF3F51B5),
    brand: PlexBrandConfig(
      brandPrimary: Color(0xFF3F51B5),
      success: Color(0xFF2E7D32),
      warning: Color(0xFFF9A825),
      danger: Color(0xFFC62828),
      info: Color(0xFF3949AB),
    ),
  );

  static const PlexThemePreset emerald = PlexThemePreset(
    id: 'emerald',
    name: 'Emerald',
    seed: Color(0xFF059669),
    brand: PlexBrandConfig(
      brandPrimary: Color(0xFF059669),
      success: Color(0xFF047857),
      warning: Color(0xFFD97706),
      danger: Color(0xFFDC2626),
      info: Color(0xFF0D9488),
    ),
  );

  static const PlexThemePreset amber = PlexThemePreset(
    id: 'amber',
    name: 'Amber',
    seed: Color(0xFFD97706),
    brand: PlexBrandConfig(
      brandPrimary: Color(0xFFD97706),
      brandInk: Color(0xFF3E2A12),
      success: Color(0xFF3F6212),
      warning: Color(0xFFB45309),
      danger: Color(0xFFB91C1C),
      info: Color(0xFFB45309),
    ),
  );

  static const PlexThemePreset rose = PlexThemePreset(
    id: 'rose',
    name: 'Rose',
    seed: Color(0xFFE11D48),
    brand: PlexBrandConfig(
      brandPrimary: Color(0xFFE11D48),
      success: Color(0xFF15803D),
      warning: Color(0xFFEA580C),
      danger: Color(0xFFBE123C),
      info: Color(0xFFDB2777),
    ),
  );

  static const PlexThemePreset slate = PlexThemePreset(
    id: 'slate',
    name: 'Slate',
    seed: Color(0xFF475569),
    brand: PlexBrandConfig(
      brandPrimary: Color(0xFF475569),
      brandInk: Color(0xFF1E293B),
      success: Color(0xFF3F6212),
      warning: Color(0xFFA16207),
      danger: Color(0xFFB91C1C),
      info: Color(0xFF334155),
    ),
  );

  static const PlexThemePreset contrast = PlexThemePreset(
    id: 'contrast',
    name: 'Contrast',
    seed: Color(0xFF111827),
    brand: PlexBrandConfig(
      brandPrimary: Color(0xFF111827),
      brandInk: Color(0xFF000000),
      success: Color(0xFF14532D),
      warning: Color(0xFF9A3412),
      danger: Color(0xFF7F1D1D),
      info: Color(0xFF1E3A8A),
    ),
  );

  /// Default catalog shipped with Plex.
  static const List<PlexThemePreset> builtIn = <PlexThemePreset>[
    plex,
    cyan,
    indigo,
    emerald,
    amber,
    rose,
    slate,
    contrast,
  ];

  static PlexThemePreset? byId(
    String? id, {
    List<PlexThemePreset> presets = builtIn,
  }) {
    if (id == null || id == customId) return null;
    for (final PlexThemePreset preset in presets) {
      if (preset.id == id) return preset;
    }
    return null;
  }
}

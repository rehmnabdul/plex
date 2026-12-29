import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_utils/plex_dimensions.dart';
import 'package:plex/plex_widgets/plex_card.dart';
import 'package:plex/plex_widgets/plex_form_field_widgets.dart';
import 'package:plex_app/theme/gallery_theme_controller.dart';
import 'package:plex_app/widgets/gallery_chrome.dart';

class ThemeStudioPage extends StatefulWidget {
  const ThemeStudioPage({super.key});

  @override
  State<ThemeStudioPage> createState() => _ThemeStudioPageState();
}

class _ThemeStudioPageState extends State<ThemeStudioPage> {
  final GalleryThemeController _theme = const GalleryThemeController();
  final TextEditingController _preview = TextEditingController(text: 'Preview');

  @override
  void dispose() {
    _preview.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens colors = PlexThemeData.of(context).colors;
    return GalleryPage(
      title: 'Theme Studio',
      description: 'Switch named presets, seed color, brightness, and density. Changes persist through PlexTheme.',
      group: 'Foundations',
      children: <Widget>[
        DemoSection(
          title: 'Presets',
          child: Wrap(
            spacing: PlexDim.small,
            runSpacing: PlexDim.small,
            children: <Widget>[
              for (final PlexThemePreset preset in _theme.presets)
                ChoiceChip(
                  selected: _theme.presetId == preset.id,
                  avatar: CircleAvatar(backgroundColor: preset.seed),
                  label: Text(preset.name),
                  onSelected: (_) async {
                    await _theme.setPreset(preset.id);
                    await _refresh();
                  },
                ),
            ],
          ),
        ),
        DemoSection(
          title: 'Custom seed',
          subtitle: 'Applies a custom seed and marks the preset as custom.',
          child: VariantRow(
            children: <Widget>[
              for (final Color color in const <Color>[
                Color(0xFF26A9E1),
                Color(0xFF7C3AED),
                Color(0xFF0F766E),
                Color(0xFFBE123C),
              ])
                InkWell(
                  onTap: () async {
                    await _theme.setSeed(color);
                    await _refresh();
                  },
                  child: CircleAvatar(backgroundColor: color, radius: 16),
                ),
            ],
          ),
        ),
        DemoSection(
          title: 'Brightness and density',
          child: VariantRow(
            children: <Widget>[
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'System'),
                buttonType: PlexButtonType.outlined,
                buttonClick: () {
                  PlexTheme.applyBrightnessMode(ThemeMode.system);
                  setState(() {});
                },
              ),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Light'),
                buttonType: PlexButtonType.outlined,
                buttonClick: () {
                  PlexTheme.applyBrightnessMode(ThemeMode.light);
                  setState(() {});
                },
              ),
              PlexFormFieldButton(
                properties: const PlexFormFieldGeneric(title: 'Dark'),
                buttonType: PlexButtonType.outlined,
                buttonClick: () {
                  PlexTheme.applyBrightnessMode(ThemeMode.dark);
                  setState(() {});
                },
              ),
              PlexFormFieldButton(
                properties: PlexFormFieldGeneric(
                  title: switch (_theme.density) {
                    PlexDensity.standard => 'Standard',
                    PlexDensity.comfortable => 'Comfortable',
                    PlexDensity.compact => 'Compact',
                  },
                ),
                buttonClick: () async {
                  await _theme.setDensity(switch (_theme.density) {
                    PlexDensity.standard => PlexDensity.comfortable,
                    PlexDensity.comfortable => PlexDensity.compact,
                    PlexDensity.compact => PlexDensity.standard,
                  });
                  await _refresh();
                },
              ),
            ],
          ),
        ),
        DemoSection(
          title: 'Live preview',
          child: PlexCard(
            color: colors.surfaceCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PlexFormFieldInput(
                  properties: const PlexFormFieldGeneric(title: 'Sample field'),
                  inputController: _preview,
                ),
                PlexFormFieldButton(
                  properties: const PlexFormFieldGeneric(
                    title: 'Primary action',
                  ),
                  buttonClick: () {},
                ),
              ],
            ),
          ),
        ),
        DemoSection(
          title: 'Token inspector',
          child: VariantRow(
            children: <Widget>[
              TokenSwatch(label: 'Page', color: colors.surfacePage),
              TokenSwatch(label: 'Card', color: colors.surfaceCard),
              TokenSwatch(label: 'Sunken', color: colors.surfaceSunken),
              TokenSwatch(label: 'Brand', color: colors.brandPrimary),
              TokenSwatch(label: 'Success', color: colors.statusSuccess),
              TokenSwatch(label: 'Warning', color: colors.statusWarning),
              TokenSwatch(label: 'Danger', color: colors.statusDanger),
              TokenSwatch(label: 'Info', color: colors.statusInfo),
            ],
          ),
        ),
      ],
    );
  }
}

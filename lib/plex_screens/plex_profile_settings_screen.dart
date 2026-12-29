import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_package.dart';
import 'package:plex/plex_screens/plex_screen.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_user.dart';
import 'package:plex/plex_utils/plex_dimensions.dart';
import 'package:plex/plex_utils/plex_widgets.dart';
import 'package:plex/plex_widgets/plex_app_bar.dart';
import 'package:plex/plex_widgets/plex_card.dart';
import 'package:plex/plex_widgets/plex_network_image.dart';

const List<Color> _kProfileSeedSwatches = <Color>[
  Color(0xFF26A9E1),
  Color(0xFF7C3AED),
  Color(0xFF0F766E),
  Color(0xFFBE123C),
  Color(0xFFD97706),
  Color(0xFF475569),
];

const double _kProfileDialogWideBreakpoint = 840;

/// Opens profile and settings in a large dialog.
Future<void> showPlexProfileSettingsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext dialogContext) {
      final Size size = MediaQuery.sizeOf(dialogContext);
      final bool compact = size.width < 720;
      final double width = compact
          ? size.width
          : (size.width * 0.92).clamp(760.0, 1180.0);
      final double height = compact
          ? size.height * 0.94
          : (size.height * 0.90).clamp(560.0, 880.0);
      return Dialog(
        insetPadding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 28,
          vertical: compact ? 16 : 24,
        ),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: width,
          height: height,
          child: const PlexProfileSettingsPanel(showCloseButton: true),
        ),
      );
    },
  );
}

/// App-bar capsule that opens [PlexProfileSettingsPanel] in a dialog.
class PlexUserCapsule extends StatefulWidget {
  const PlexUserCapsule({super.key, this.onTap, this.compact = false});

  final VoidCallback? onTap;
  final bool compact;

  @override
  State<PlexUserCapsule> createState() => _PlexUserCapsuleState();
}

class _PlexUserCapsuleState extends State<PlexUserCapsule> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final PlexUser? user = PlexApp.app.getUser();
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String label =
        user?.getLoggedInFullName() ??
        user?.getLoggedInUsername() ??
        'Settings';
    final String tooltip = user == null ? 'Settings' : 'Profile and settings';

    return Tooltip(
      message: tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          decoration: ShapeDecoration(
            color: _hovered
                ? colors.secondaryContainer
                : colors.surfaceContainerHighest,
            shape: StadiumBorder(
              side: BorderSide(
                color: _hovered
                    ? colors.outline.withValues(alpha: 0.35)
                    : colors.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            shape: const StadiumBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap:
                  widget.onTap ?? () => showPlexProfileSettingsDialog(context),
              customBorder: const StadiumBorder(),
              child: Padding(
                padding: EdgeInsets.fromLTRB(widget.compact ? 4 : 12, 4, 4, 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (!widget.compact) ...<Widget>[
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 140),
                        child: Text(
                          label,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: PlexFontSize.small,
                            fontWeight: FontWeight.w600,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: PlexDim.small),
                    ],
                    _ProfileAvatar(user: user, size: 32),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Built-in profile and global settings page.
class PlexProfileSettingsScreen extends PlexScreen {
  const PlexProfileSettingsScreen({
    super.key,
    super.useScaffold = true,
    super.useBackground,
    super.backgroundType,
  });

  @override
  PlexState<PlexProfileSettingsScreen> createState() =>
      _PlexProfileSettingsScreenState();
}

class _PlexProfileSettingsScreenState
    extends PlexState<PlexProfileSettingsScreen> {
  @override
  PreferredSizeWidget? buildAppBar() {
    return const PlexAppBar(title: Text('Profile and settings'));
  }

  @override
  Widget buildBody() {
    return const PlexProfileSettingsPanel();
  }
}

/// Profile and settings content used by the dialog and optional full page.
class PlexProfileSettingsPanel extends StatefulWidget {
  const PlexProfileSettingsPanel({super.key, this.showCloseButton = false});

  final bool showCloseButton;

  @override
  State<PlexProfileSettingsPanel> createState() =>
      _PlexProfileSettingsPanelState();
}

class _PlexProfileSettingsPanelState extends State<PlexProfileSettingsPanel> {
  PlexDashboardConfig? get _dashboard => PlexApp.app.dashboardConfig;

  Future<void> _refresh() async {
    if (mounted) setState(() {});
  }

  Future<void> _reset() async {
    await PlexTheme.resetAppearance();
    enablePlexAnimations();
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final PlexUser? user = PlexApp.app.getUser();
    final PlexColorTokens tokens = PlexThemeData.of(context).colors;
    return ColoredBox(
      color: tokens.surfacePage,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (widget.showCloseButton)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                PlexDim.medium,
                PlexDim.small,
                PlexDim.small,
                0,
              ),
              child: Row(
                children: <Widget>[
                  const Spacer(),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final bool wide =
                    constraints.maxWidth >= _kProfileDialogWideBreakpoint;
                final Widget profile = _ProfileHeader(user: user);
                final Widget? appearance = (_dashboard?.showThemeSwitch ?? true)
                    ? _AppearanceCard(onChanged: _refresh)
                    : null;
                final Widget? motion = (_dashboard?.showAnimationSwitch ?? true)
                    ? _AnimationsCard(onChanged: _refresh)
                    : null;
                final Widget session = _SessionCard(onReset: _reset);

                if (!wide) {
                  return ListView(
                    padding: const EdgeInsets.all(PlexDim.medium),
                    children: <Widget>[
                      profile,
                      const SizedBox(height: PlexDim.medium),
                      if (appearance != null) ...<Widget>[
                        appearance,
                        const SizedBox(height: PlexDim.medium),
                      ],
                      if (motion != null) ...<Widget>[
                        motion,
                        const SizedBox(height: PlexDim.medium),
                      ],
                      session,
                    ],
                  );
                }

                return Padding(
                  padding: const EdgeInsets.all(PlexDim.medium),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        flex: 4,
                        child: ListView(
                          children: <Widget>[
                            profile,
                            if (motion != null) ...<Widget>[
                              const SizedBox(height: PlexDim.medium),
                              motion,
                            ],
                            const SizedBox(height: PlexDim.medium),
                            session,
                          ],
                        ),
                      ),
                      const SizedBox(width: PlexDim.medium),
                      Expanded(
                        flex: 6,
                        child: ListView(
                          children: <Widget>[
                            if (appearance != null) appearance,
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final PlexUser? user;

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens tokens = PlexThemeData.of(context).colors;
    final Color seed = PlexTheme.getActiveSeed();

    return _SettingsCard(
      padding: EdgeInsets.zero,
      child: Stack(
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                height: 92,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      seed.withValues(alpha: 0.92),
                      seed.withValues(alpha: 0.55),
                      tokens.surfaceSunken,
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  PlexDim.medium,
                  52,
                  PlexDim.medium,
                  PlexDim.medium,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      user?.getLoggedInFullName() ?? 'Guest',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: tokens.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user == null
                          ? 'This app is running without a signed-in user.'
                          : user!.getLoggedInUsername(),
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: tokens.textSecondary),
                    ),
                    if (user != null) ...<Widget>[
                      const SizedBox(height: PlexDim.small),
                      _InfoRow(
                        icon: Icons.mail_outline,
                        label: user!.getLoggedInEmail(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            left: PlexDim.medium,
            top: 50,
            child: _ProfileAvatar(user: user, size: 84, ring: true),
          ),
        ],
      ),
    );
  }
}

class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard({required this.onChanged});

  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    final PlexDashboardConfig? dashboard = PlexApp.app.dashboardConfig;
    final bool showPresets = dashboard?.showThemePresetSwitch ?? true;
    final bool showDensity = dashboard?.showDensitySwitch ?? true;
    final bool showBrightness = dashboard?.showBrightnessSwitch ?? true;
    final String? presetId = PlexTheme.getThemePresetId();
    final Color activeSeed = PlexTheme.getActiveSeed();
    final PlexColorTokens tokens = PlexThemeData.of(context).colors;

    return _SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const _SectionHeader(
            icon: Icons.palette_outlined,
            title: 'Appearance',
            subtitle: 'Theme color, brightness, and layout density.',
          ),
          if (showPresets) ...<Widget>[
            const SizedBox(height: PlexDim.medium),
            const _FieldLabel('Theme color'),
            const SizedBox(height: PlexDim.small),
            Wrap(
              spacing: PlexDim.small,
              runSpacing: PlexDim.small,
              children: <Widget>[
                for (final PlexThemePreset preset in PlexTheme.themePresets)
                  _PresetChip(
                    preset: preset,
                    selected: presetId == preset.id,
                    onTap: () async {
                      await PlexTheme.setThemePreset(preset.id);
                      await onChanged();
                    },
                  ),
              ],
            ),
            const SizedBox(height: PlexDim.medium),
            const _FieldLabel('Custom seed'),
            const SizedBox(height: PlexDim.small),
            Wrap(
              spacing: PlexDim.smallMedium,
              runSpacing: PlexDim.small,
              children: <Widget>[
                for (final Color color in _kProfileSeedSwatches)
                  _SeedSwatch(
                    color: color,
                    selected:
                        activeSeed.toARGB32() == color.toARGB32() &&
                        presetId == PlexThemePresets.customId,
                    onTap: () async {
                      await PlexTheme.setSeedColor(color);
                      await onChanged();
                    },
                  ),
              ],
            ),
          ],
          if (showBrightness) ...<Widget>[
            const SizedBox(height: PlexDim.medium),
            const _FieldLabel('Brightness'),
            const SizedBox(height: PlexDim.small),
            Row(
              children: <Widget>[
                for (final ThemeMode mode in ThemeMode.values) ...<Widget>[
                  if (mode != ThemeMode.values.first)
                    const SizedBox(width: PlexDim.small),
                  Expanded(
                    child: _ChoiceTile(
                      selected: PlexTheme.getBrightnessMode() == mode,
                      icon: switch (mode) {
                        ThemeMode.system => Icons.brightness_auto_outlined,
                        ThemeMode.light => Icons.light_mode_outlined,
                        ThemeMode.dark => Icons.dark_mode_outlined,
                      },
                      label: switch (mode) {
                        ThemeMode.system => 'System',
                        ThemeMode.light => 'Light',
                        ThemeMode.dark => 'Dark',
                      },
                      onTap: () async {
                        PlexTheme.applyBrightnessMode(mode);
                        await onChanged();
                      },
                    ),
                  ),
                ],
              ],
            ),
          ],
          if (showDensity) ...<Widget>[
            const SizedBox(height: PlexDim.medium),
            const _FieldLabel('Density'),
            const SizedBox(height: PlexDim.small),
            Row(
              children: <Widget>[
                Expanded(
                  child: _ChoiceTile(
                    selected: PlexTheme.getDensity() == PlexDensity.standard,
                    icon: Icons.view_agenda_outlined,
                    label: 'Standard',
                    onTap: () async {
                      await PlexTheme.setDensity(PlexDensity.standard);
                      await onChanged();
                    },
                  ),
                ),
                const SizedBox(width: PlexDim.small),
                Expanded(
                  child: _ChoiceTile(
                    selected: PlexTheme.getDensity() == PlexDensity.comfortable,
                    icon: Icons.density_medium,
                    label: 'Comfortable',
                    onTap: () async {
                      await PlexTheme.setDensity(PlexDensity.comfortable);
                      await onChanged();
                    },
                  ),
                ),
                const SizedBox(width: PlexDim.small),
                Expanded(
                  child: _ChoiceTile(
                    selected: PlexTheme.getDensity() == PlexDensity.compact,
                    icon: Icons.view_headline,
                    label: 'Compact',
                    onTap: () async {
                      await PlexTheme.setDensity(PlexDensity.compact);
                      await onChanged();
                    },
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: PlexDim.medium),
          Container(
            padding: const EdgeInsets.all(PlexDim.smallMedium),
            decoration: BoxDecoration(
              color: tokens.surfaceSunken,
              borderRadius: BorderRadius.circular(PlexRadius.lg),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: activeSeed,
                    shape: BoxShape.circle,
                    border: Border.all(color: tokens.borderDefault),
                  ),
                ),
                const SizedBox(width: PlexDim.small),
                Expanded(
                  child: Text(
                    'Active seed  ·  ${PlexTheme.getBrightnessMode().name}  ·  ${PlexTheme.getDensity().name}',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: tokens.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimationsCard extends StatelessWidget {
  const _AnimationsCard({required this.onChanged});

  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens tokens = PlexThemeData.of(context).colors;
    return _SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const _SectionHeader(
            icon: Icons.animation_outlined,
            title: 'Motion',
            subtitle: 'Control animation on Plex widgets.',
          ),
          const SizedBox(height: PlexDim.small),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(
              Icons.motion_photos_on_outlined,
              color: tokens.textBrand,
            ),
            title: const Text('Animations'),
            subtitle: const Text('Enable motion on Plex widgets.'),
            value: isPlexAnimationsEnable(),
            onChanged: (bool value) async {
              if (value) {
                enablePlexAnimations();
              } else {
                disablePlexAnimations();
              }
              await onChanged();
            },
          ),
        ],
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.onReset});

  final Future<void> Function() onReset;

  @override
  Widget build(BuildContext context) {
    final PlexAppInfo info = PlexApp.app.appInfo;
    final PlexColorTokens tokens = PlexThemeData.of(context).colors;
    return _SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const _SectionHeader(
            icon: Icons.apps_outlined,
            title: 'App',
            subtitle: 'Session, about, and appearance reset.',
          ),
          const SizedBox(height: PlexDim.medium),
          Row(
            children: <Widget>[
              SizedBox(
                width: 40,
                height: 40,
                child: PlexApp.app.getLogo(context),
              ),
              const SizedBox(width: PlexDim.smallMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      info.title,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    if (info.versionName != null)
                      Text(
                        'Version ${info.versionName}',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: tokens.textMuted),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: PlexDim.small),
          const Divider(height: PlexDim.large),
          _ActionRow(
            icon: Icons.restart_alt,
            title: 'Reset appearance',
            subtitle: 'Restore theme, density, brightness, and motion.',
            onTap: onReset,
          ),
          if (info.versionName != null)
            _ActionRow(
              icon: Icons.info_outline,
              title: 'About',
              subtitle: 'App name, version, and legal information.',
              onTap: () async => PlexApp.app.showAboutDialogue(context),
            ),
          if (PlexApp.app.useAuthorization)
            _ActionRow(
              icon: Icons.logout,
              title: 'Logout',
              subtitle: 'Sign out of this session.',
              danger: true,
              onTap: () async {
                final NavigatorState navigator = Navigator.of(context);
                if (navigator.canPop()) {
                  navigator.pop();
                }
                PlexApp.app.logout();
              },
            ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens tokens = PlexThemeData.of(context).colors;
    return PlexCard(
      elevation: 0,
      color: tokens.surfaceCard,
      borderWidth: 1,
      borderColor: tokens.borderSubtle,
      cornerRadius: PlexRadius.xl,
      padding: padding ?? const EdgeInsets.all(PlexDim.medium),
      child: child,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens tokens = PlexThemeData.of(context).colors;
    return Row(
      children: <Widget>[
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: tokens.surfaceSunken,
            borderRadius: BorderRadius.circular(PlexRadius.lg),
          ),
          child: Icon(icon, size: 20, color: tokens.textBrand),
        ),
        const SizedBox(width: PlexDim.smallMedium),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: tokens.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  final PlexThemePreset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens tokens = PlexThemeData.of(context).colors;
    return Material(
      color: selected
          ? preset.seed.withValues(alpha: 0.16)
          : tokens.surfaceSunken,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? preset.seed : tokens.borderSubtle,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: preset.seed,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: PlexDim.small),
              Text(
                preset.name,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SeedSwatch extends StatelessWidget {
  const _SeedSwatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message:
          '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? Colors.white : Colors.transparent,
              width: 2,
            ),
            boxShadow: selected
                ? <BoxShadow>[
                    BoxShadow(
                      color: color.withValues(alpha: 0.45),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: selected
              ? const Icon(Icons.check, size: 16, color: Colors.white)
              : null,
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens tokens = PlexThemeData.of(context).colors;
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Material(
      color: selected ? colors.primaryContainer : tokens.surfaceSunken,
      borderRadius: BorderRadius.circular(PlexRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(PlexRadius.lg),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: PlexDim.smallMedium,
            horizontal: PlexDim.small,
          ),
          child: Column(
            children: <Widget>[
              Icon(
                icon,
                color: selected
                    ? colors.onPrimaryContainer
                    : tokens.textSecondary,
              ),
              const SizedBox(height: PlexDim.smallest),
              Text(
                label,
                style: TextStyle(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? colors.onPrimaryContainer
                      : tokens.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Future<void> Function() onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens tokens = PlexThemeData.of(context).colors;
    final Color color = danger ? tokens.statusDanger : tokens.textPrimary;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: danger ? tokens.statusDanger : tokens.textBrand,
      ),
      title: Text(
        title,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle),
      trailing: Icon(Icons.chevron_right, color: tokens.textMuted),
      onTap: onTap,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final PlexColorTokens tokens = PlexThemeData.of(context).colors;
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: tokens.textMuted),
        const SizedBox(width: PlexDim.small),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: tokens.textSecondary),
          ),
        ),
      ],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.user,
    required this.size,
    this.ring = false,
  });

  final PlexUser? user;
  final double size;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String? pictureUrl = user?.getPictureUrl();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.secondary,
        shape: BoxShape.circle,
        border: ring
            ? Border.all(color: Colors.white, width: 3)
            : Border.all(color: colors.outlineVariant.withValues(alpha: 0.5)),
        boxShadow: ring
            ? <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: pictureUrl != null
          ? PlexNetworkImage(
              imageUrl: pictureUrl,
              errorWidget: (context, url, error) => _fallback(colors),
            )
          : _fallback(colors),
    );
  }

  Widget _fallback(ColorScheme colors) {
    if (user == null) {
      return Icon(Icons.settings, color: colors.onSecondary, size: size * 0.5);
    }
    return Center(
      child: Text(
        user!.getInitials(),
        style: TextStyle(
          color: colors.onSecondary,
          fontWeight: FontWeight.bold,
          fontSize: size * 0.32,
        ),
      ),
    );
  }
}

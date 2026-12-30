import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_theme.dart';
import 'package:plex/plex_utils/plex_dimensions.dart';

/// Context-menu actions for a dashboard tab.
enum PlexDashboardTabMenuAction {
  closeThis,
  closeOthers,
  closeAll,
  closeLeft,
  closeRight,
}

/// Distinct hues used when a dashboard route has no explicit tab color.
const List<Color> plexDashboardTabPalette = <Color>[
  Color(0xFF2563EB),
  Color(0xFF059669),
  Color(0xFFD97706),
  Color(0xFFE11D48),
  Color(0xFF7C3AED),
  Color(0xFF0891B2),
  Color(0xFFEA580C),
  Color(0xFF4F46E5),
];

/// Stable palette color for [route], independent of tab order.
Color plexDashboardTabColorForRoute(String route) {
  int hash = 0;
  for (final int unit in route.codeUnits) {
    hash = 0x1fffffff & (hash + unit);
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    hash ^= hash >> 6;
  }
  hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
  hash ^= hash >> 11;
  hash = 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  return plexDashboardTabPalette[hash.abs() % plexDashboardTabPalette.length];
}

/// Route [color] when set, otherwise a stable palette color for [route].
Color plexDashboardTabBaseColor({required String route, Color? color}) {
  return color ?? plexDashboardTabColorForRoute(route);
}

/// Light unselected fill, or a slightly darker selected fill, derived from [base].
Color plexDashboardTabFill({
  required Color base,
  required bool selected,
  required Brightness brightness,
}) {
  if (brightness == Brightness.dark) {
    return Color.lerp(base, const Color(0xFF181D25), selected ? 0.58 : 0.82)!;
  }
  return Color.lerp(base, Colors.white, selected ? 0.72 : 0.92)!;
}

/// Inactive tab height inside the strip.
const double plexDashboardTabHeight = PlexDim.large;

/// Selected tabs grow upward by this amount.
const double plexDashboardSelectedTabExtraHeight = PlexDim.smallest;

/// Darker same-hue border derived from [base].
Color plexDashboardTabBorder(Color base) {
  return Color.lerp(base, Colors.black, 0.28)!;
}

/// Browser-style tab strip for dashboard pages.
class PlexDashboardTabBar extends StatefulWidget {
  const PlexDashboardTabBar({
    super.key,
    required this.titles,
    required this.activeIndex,
    required this.onSelect,
    required this.onClose,
    this.onCloseOthers,
    this.onCloseAll,
    this.onCloseLeft,
    this.onCloseRight,
    this.colorful = false,
    this.colors = const <Color>[],
  });

  /// Tab labels in strip order.
  final List<String> titles;

  /// Index of the visible tab.
  final int activeIndex;

  /// When true, each tab uses a light tint of [colors] with matching text.
  final bool colorful;

  /// Base colors aligned with [titles]. Used only when [colorful] is true.
  final List<Color> colors;

  /// Called when a tab body is tapped.
  final ValueChanged<int> onSelect;

  /// Called when a tab close button is tapped.
  final ValueChanged<int> onClose;

  /// Called when Close other tabs is chosen for a tab.
  final ValueChanged<int>? onCloseOthers;

  /// Called when Close all tabs is chosen.
  final VoidCallback? onCloseAll;

  /// Called when Close left tabs is chosen for a tab.
  final ValueChanged<int>? onCloseLeft;

  /// Called when Close right tabs is chosen for a tab.
  final ValueChanged<int>? onCloseRight;

  @override
  State<PlexDashboardTabBar> createState() => _PlexDashboardTabBarState();
}

class _PlexDashboardTabBarState extends State<PlexDashboardTabBar> {
  final ScrollController _scrollController = ScrollController();
  final List<GlobalKey> _tabKeys = <GlobalKey>[];

  @override
  void initState() {
    super.initState();
    _syncTabKeys();
    if (kIsWeb) {
      BrowserContextMenu.disableContextMenu();
    }
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollActiveIntoView(),
    );
  }

  @override
  void didUpdateWidget(covariant PlexDashboardTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTabKeys();
    if (oldWidget.activeIndex != widget.activeIndex ||
        oldWidget.titles.length != widget.titles.length) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollActiveIntoView(),
      );
    }
  }

  @override
  void dispose() {
    if (kIsWeb) {
      BrowserContextMenu.enableContextMenu();
    }
    _scrollController.dispose();
    super.dispose();
  }

  void _syncTabKeys() {
    while (_tabKeys.length < widget.titles.length) {
      _tabKeys.add(GlobalKey());
    }
    if (_tabKeys.length > widget.titles.length) {
      _tabKeys.removeRange(widget.titles.length, _tabKeys.length);
    }
  }

  void _handleMenuAction(int index, PlexDashboardTabMenuAction action) {
    switch (action) {
      case PlexDashboardTabMenuAction.closeThis:
        widget.onClose(index);
      case PlexDashboardTabMenuAction.closeOthers:
        widget.onCloseOthers?.call(index);
      case PlexDashboardTabMenuAction.closeAll:
        widget.onCloseAll?.call();
      case PlexDashboardTabMenuAction.closeLeft:
        widget.onCloseLeft?.call(index);
      case PlexDashboardTabMenuAction.closeRight:
        widget.onCloseRight?.call(index);
    }
  }

  void _scrollActiveIntoView() {
    if (!mounted) return;
    if (widget.activeIndex < 0 || widget.activeIndex >= _tabKeys.length) {
      return;
    }
    final BuildContext? tabContext =
        _tabKeys[widget.activeIndex].currentContext;
    if (tabContext == null) return;
    Scrollable.ensureVisible(
      tabContext,
      alignment: 0.5,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: SelectionContainer.disabled(
        child: SizedBox(
          height:
              plexDashboardTabHeight +
              plexDashboardSelectedTabExtraHeight +
              PlexDim.smallest,
          width: double.infinity,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(
                PlexDim.small,
                PlexDim.smallest,
                PlexDim.small,
                0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (int index = 0; index < widget.titles.length; index++)
                    Padding(
                      key: _tabKeys[index],
                      padding: const EdgeInsets.only(right: PlexDim.smallest),
                      child: _PlexDashboardTab(
                        title: widget.titles[index],
                        selected: index == widget.activeIndex,
                        colorful: widget.colorful,
                        color: widget.colorful
                            ? (index < widget.colors.length
                                  ? widget.colors[index]
                                  : plexDashboardTabPalette[index %
                                        plexDashboardTabPalette.length])
                            : null,
                        canCloseLeft: index > 0,
                        canCloseRight: index < widget.titles.length - 1,
                        canCloseOthers: widget.titles.length > 1,
                        onSelect: () => widget.onSelect(index),
                        onClose: () => widget.onClose(index),
                        onMenuAction: (PlexDashboardTabMenuAction action) {
                          _handleMenuAction(index, action);
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlexDashboardTab extends StatefulWidget {
  const _PlexDashboardTab({
    required this.title,
    required this.selected,
    required this.colorful,
    required this.canCloseLeft,
    required this.canCloseRight,
    required this.canCloseOthers,
    required this.onSelect,
    required this.onClose,
    required this.onMenuAction,
    this.color,
  });

  final String title;
  final bool selected;
  final bool colorful;
  final Color? color;
  final bool canCloseLeft;
  final bool canCloseRight;
  final bool canCloseOthers;
  final VoidCallback onSelect;
  final VoidCallback onClose;
  final ValueChanged<PlexDashboardTabMenuAction> onMenuAction;

  @override
  State<_PlexDashboardTab> createState() => _PlexDashboardTabState();
}

class _PlexDashboardTabState extends State<_PlexDashboardTab> {
  Offset? _secondaryTapPosition;
  bool _menuOpen = false;

  Future<void> _showContextMenu() async {
    final Offset? tapPosition = _secondaryTapPosition;
    if (tapPosition == null || !mounted || _menuOpen) return;
    _menuOpen = true;
    PlexDashboardTabMenuAction? action;
    try {
      final RenderBox overlay =
          Overlay.of(context).context.findRenderObject()! as RenderBox;
      action = await showMenu<PlexDashboardTabMenuAction>(
        context: context,
        position: RelativeRect.fromRect(
          tapPosition & const Size(1, 1),
          Offset.zero & overlay.size,
        ),
        items: <PopupMenuEntry<PlexDashboardTabMenuAction>>[
          const PopupMenuItem<PlexDashboardTabMenuAction>(
            value: PlexDashboardTabMenuAction.closeThis,
            child: Text('Close this tab'),
          ),
          PopupMenuItem<PlexDashboardTabMenuAction>(
            value: PlexDashboardTabMenuAction.closeOthers,
            enabled: widget.canCloseOthers,
            child: const Text('Close other tabs'),
          ),
          const PopupMenuItem<PlexDashboardTabMenuAction>(
            value: PlexDashboardTabMenuAction.closeAll,
            child: Text('Close all tabs'),
          ),
          PopupMenuItem<PlexDashboardTabMenuAction>(
            value: PlexDashboardTabMenuAction.closeLeft,
            enabled: widget.canCloseLeft,
            child: const Text('Close left tabs'),
          ),
          PopupMenuItem<PlexDashboardTabMenuAction>(
            value: PlexDashboardTabMenuAction.closeRight,
            enabled: widget.canCloseRight,
            child: const Text('Close right tabs'),
          ),
        ],
      );
    } finally {
      _menuOpen = false;
    }
    if (action == null) return;
    widget.onMenuAction(action);
  }

  void _queueContextMenu(Offset position) {
    _secondaryTapPosition = position;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showContextMenu();
    });
  }

  @override
  Widget build(BuildContext context) {
    final PlexThemeData tokens = PlexThemeData.of(context);
    final Color? tabColor = widget.colorful ? widget.color : null;
    final Color foreground =
        tabColor ??
        (widget.selected
            ? tokens.colors.textPrimary
            : tokens.colors.textSecondary);
    final Color closeColor = tabColor ?? tokens.colors.textMuted;
    final Color fillColor = tabColor == null
        ? Colors.transparent
        : plexDashboardTabFill(
            base: tabColor,
            selected: widget.selected,
            brightness: Theme.of(context).brightness,
          );
    final BorderRadius radius = const BorderRadius.vertical(
      top: Radius.circular(PlexRadius.md),
    );
    final Color borderColor = tabColor != null
        ? plexDashboardTabBorder(tabColor)
        : (widget.selected
              ? tokens.colors.brandPrimary
              : tokens.colors.borderSubtle);

    final double tabHeight = widget.selected
        ? plexDashboardTabHeight + plexDashboardSelectedTabExtraHeight
        : plexDashboardTabHeight;

    return Material(
      color: fillColor,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: borderColor, width: widget.selected ? 1.5 : 1),
      ),
      child: SizedBox(
        height: tabHeight,
        child: Semantics(
          button: true,
          selected: widget.selected,
          label: widget.title,
          explicitChildNodes: true,
          child: Listener(
            onPointerDown: (PointerDownEvent event) {
              if (event.buttons != kSecondaryMouseButton) return;
              _queueContextMenu(event.position);
            },
            child: InkWell(
              onTap: widget.onSelect,
              onSecondaryTapDown: (TapDownDetails details) {
                _queueContextMenu(details.globalPosition);
              },
              borderRadius: radius,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 148, maxWidth: 260),
                child: Padding(
                  padding: const EdgeInsets.only(right: PlexDim.medium),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      IconButton(
                        tooltip: 'Close',
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: PlexDim.large,
                          minHeight: PlexDim.large,
                        ),
                        iconSize: PlexDim.medium,
                        color: closeColor,
                        onPressed: widget.onClose,
                        icon: const Icon(Icons.close),
                      ),
                      Flexible(
                        child: ExcludeSemantics(
                          child: Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: foreground,
                              fontSize: PlexFontSize.normal,
                              fontWeight: widget.selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

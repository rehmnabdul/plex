import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_route.dart';
import 'package:plex_app/pages/buttons/button_pages.dart';
import 'package:plex_app/pages/catalog/catalog_home_page.dart';
import 'package:plex_app/pages/catalog/group_overview_page.dart';
import 'package:plex_app/pages/feedback/feedback_pages.dart';
import 'package:plex_app/pages/forms/form_pages.dart';
import 'package:plex_app/pages/foundations/theme_studio_page.dart';
import 'package:plex_app/pages/foundations/tokens_page.dart';
import 'package:plex_app/pages/foundations/typography_page.dart';
import 'package:plex_app/pages/inputs/input_pages.dart';
import 'package:plex_app/pages/layout/layout_pages.dart';
import 'package:plex_app/pages/legacy/legacy_pages.dart';
import 'package:plex_app/pages/loading/loading_pages.dart';
import 'package:plex_app/pages/media/media_pages.dart';
import 'package:plex_app/pages/navigation/navigation_pages.dart';
import 'package:plex_app/pages/shell/shell_pages.dart';
import 'package:plex_app/pages/state/state_pages.dart';
import 'package:plex_app/pages/tables/table_pages.dart';

class GalleryGroup {
  const GalleryGroup({
    required this.id,
    required this.title,
    required this.description,
    required this.route,
    required this.icon,
  });

  final String id;
  final String title;
  final String description;
  final String route;
  final IconData icon;

  int get pageCount => GalleryRoutes.pagesForGroup(id).length;
}

class GalleryDestination {
  const GalleryDestination({
    required this.route,
    required this.title,
    required this.group,
    required this.groupId,
    required this.description,
    required this.icon,
    required this.builder,
    this.shortTitle,
    this.external = false,
    this.isGroup = false,
  });

  final String route;
  final String title;
  final String? shortTitle;
  final String group;
  final String groupId;
  final String description;
  final IconData icon;
  final WidgetBuilder builder;
  final bool external;
  final bool isGroup;

  bool matches(String query) {
    if (query.isEmpty) return true;
    return title.toLowerCase().contains(query) ||
        group.toLowerCase().contains(query) ||
        description.toLowerCase().contains(query) ||
        route.toLowerCase().contains(query);
  }
}

class GalleryRoutes {
  GalleryRoutes._();

  static const String catalog = '/catalog';
  static const String themes = '/themes';
  static const String tokens = '/tokens';
  static const String typography = '/typography';
  static const String buttons = '/buttons';
  static const String formFieldButton = '/buttons/form-field';
  static const String iconButton = '/buttons/icon';
  static const String inputs = '/inputs';
  static const String input = '/inputs/input';
  static const String date = '/inputs/date';
  static const String dropdown = '/inputs/dropdown';
  static const String multiSelect = '/inputs/multi-select';
  static const String autoComplete = '/inputs/autocomplete';
  static const String datePicker = '/inputs/date-picker';
  static const String selectionLists = '/inputs/selection-lists';
  static const String forms = '/forms';
  static const String formWidget = '/forms/form-widget';
  static const String tables = '/tables';
  static const String dataGrid = '/tables/data-grid';
  static const String dataTable = '/tables/data-table';
  static const String paginatedTable = '/tables/paginated';
  static const String navigation = '/navigation';
  static const String appBar = '/navigation/app-bar';
  static const String navigationRail = '/navigation/rail';
  static const String highlight = '/navigation/highlight';
  static const String layout = '/layout';
  static const String card = '/layout/card';
  static const String glassCard = '/layout/glass-card';
  static const String background = '/layout/background';
  static const String spacing = '/layout/spacing';
  static const String feedback = '/feedback';
  static const String infoSheet = '/feedback/info-sheet';
  static const String infoDialog = '/feedback/info-dialog';
  static const String toasts = '/feedback/toasts';
  static const String loading = '/loading';
  static const String loaderV1 = '/loading/v1';
  static const String loaderV2 = '/loading/v2';
  static const String shimmer = '/loading/shimmer';
  static const String screenLoading = '/loading/screen';
  static const String media = '/media';
  static const String networkImage = '/media/network-image';
  static const String gantt = '/media/gantt';
  static const String scanner = '/media/scanner';
  static const String state = '/state';
  static const String plexWidget = '/state/plex-widget';
  static const String plexRx = '/state/plex-rx';
  static const String shell = '/shell';
  static const String dashboardChrome = '/shell/dashboard';
  static const String externalRoute = '/shell/external';
  static const String notifications = '/shell/notifications';
  static const String platformDi = '/shell/di';
  static const String legacy = '/legacy';
  static const String advanceTable = '/legacy/advance-table';
  static const String inputWidget = '/legacy/input-widget';
  static const String externalDemo = '/external-demo';

  static const List<GalleryGroup> groups = <GalleryGroup>[
    GalleryGroup(
      id: 'foundations',
      title: 'Foundations',
      description: 'Themes, tokens, type, and spacing.',
      route: themes,
      icon: Icons.palette_outlined,
    ),
    GalleryGroup(
      id: 'buttons',
      title: 'Buttons',
      description: 'Form buttons and toolbar icon buttons.',
      route: buttons,
      icon: Icons.smart_button_outlined,
    ),
    GalleryGroup(
      id: 'inputs',
      title: 'Inputs',
      description: 'Text, date, dropdown, and selection sheets.',
      route: inputs,
      icon: Icons.input_outlined,
    ),
    GalleryGroup(
      id: 'forms',
      title: 'Forms',
      description: 'Model-driven PlexFormWidget.',
      route: forms,
      icon: Icons.assignment_outlined,
    ),
    GalleryGroup(
      id: 'tables',
      title: 'Tables',
      description: 'Data grid and legacy tables.',
      route: tables,
      icon: Icons.table_chart_outlined,
    ),
    GalleryGroup(
      id: 'navigation',
      title: 'Navigation',
      description: 'App bar, rail, and highlight badges.',
      route: navigation,
      icon: Icons.alt_route,
    ),
    GalleryGroup(
      id: 'layout',
      title: 'Layout',
      description: 'Cards, glass, background, and spacing.',
      route: layout,
      icon: Icons.dashboard_customize_outlined,
    ),
    GalleryGroup(
      id: 'feedback',
      title: 'Feedback',
      description: 'Sheets, dialogs, and toasts.',
      route: feedback,
      icon: Icons.feedback_outlined,
    ),
    GalleryGroup(
      id: 'loading',
      title: 'Loading',
      description: 'Loaders, shimmer, and screen overlays.',
      route: loading,
      icon: Icons.hourglass_empty,
    ),
    GalleryGroup(
      id: 'media',
      title: 'Media',
      description: 'Images, Gantt chart, and scanner.',
      route: media,
      icon: Icons.perm_media_outlined,
    ),
    GalleryGroup(
      id: 'state',
      title: 'State',
      description: 'PlexWidget and PlexRx.',
      route: state,
      icon: Icons.bolt_outlined,
    ),
    GalleryGroup(
      id: 'shell',
      title: 'Shell',
      description: 'Dashboard chrome, notifications, and DI.',
      route: shell,
      icon: Icons.web_asset_outlined,
    ),
    GalleryGroup(
      id: 'legacy',
      title: 'Legacy',
      description: 'Deprecated tables and inputs.',
      route: legacy,
      icon: Icons.history,
    ),
  ];

  static GalleryGroup groupById(String id) {
    return groups.firstWhere((GalleryGroup g) => g.id == id);
  }

  static List<GalleryDestination> pagesForGroup(String id) {
    return destinations
        .where((GalleryDestination d) => d.groupId == id && !d.isGroup)
        .toList();
  }

  static final List<GalleryDestination> destinations = <GalleryDestination>[
    _d(
      catalog,
      'Catalog',
      'Catalog',
      'catalog',
      'Gallery home',
      Icons.home_outlined,
      (_) => const CatalogHomePage(),
      shortTitle: 'Catalog',
    ),
    _d(
      themes,
      'Theme Studio',
      'Foundations',
      'foundations',
      'Presets, seed, brightness, density',
      Icons.palette_outlined,
      (_) => const ThemeStudioPage(),
      shortTitle: 'Themes',
    ),
    _d(
      inputs,
      'Inputs',
      'Inputs',
      'inputs',
      'Input widgets overview',
      Icons.input_outlined,
      (_) => const GroupOverviewPage(groupId: 'inputs'),
      isGroup: true,
    ),
    _d(
      tables,
      'Tables',
      'Tables',
      'tables',
      'Table widgets overview',
      Icons.table_chart_outlined,
      (_) => const GroupOverviewPage(groupId: 'tables'),
      isGroup: true,
    ),
    _d(
      tokens,
      'Color tokens',
      'Foundations',
      'foundations',
      'Semantic color tokens',
      Icons.invert_colors,
      (_) => const ColorTokensPage(),
    ),
    _d(
      typography,
      'Typography',
      'Foundations',
      'foundations',
      'Type, spacing, radius',
      Icons.text_fields,
      (_) => const TypographySpacingPage(),
    ),
    _d(
      buttons,
      'Buttons',
      'Buttons',
      'buttons',
      'Button widgets overview',
      Icons.smart_button_outlined,
      (_) => const GroupOverviewPage(groupId: 'buttons'),
      isGroup: true,
    ),
    _d(
      formFieldButton,
      'PlexFormFieldButton',
      'Buttons',
      'buttons',
      'Labeled form buttons',
      Icons.crop_16_9,
      (_) => const FormFieldButtonPage(),
    ),
    _d(
      iconButton,
      'PlexIconButton',
      'Buttons',
      'buttons',
      'Toolbar icon buttons',
      Icons.more_horiz,
      (_) => const IconButtonPage(),
    ),
    _d(
      input,
      'PlexFormFieldInput',
      'Inputs',
      'inputs',
      'Text and password fields',
      Icons.short_text,
      (_) => const FormFieldInputPage(),
    ),
    _d(
      date,
      'PlexFormFieldDate',
      'Inputs',
      'inputs',
      'Date and time pickers',
      Icons.event,
      (_) => const FormFieldDatePage(),
    ),
    _d(
      dropdown,
      'PlexFormFieldDropdown',
      'Inputs',
      'inputs',
      'Single select field',
      Icons.arrow_drop_down_circle_outlined,
      (_) => const FormFieldDropdownPage(),
    ),
    _d(
      multiSelect,
      'PlexFormFieldMultiSelect',
      'Inputs',
      'inputs',
      'Multi select field',
      Icons.checklist,
      (_) => const FormFieldMultiSelectPage(),
    ),
    _d(
      autoComplete,
      'PlexFormFieldAutoComplete',
      'Inputs',
      'inputs',
      'Async autocomplete',
      Icons.manage_search,
      (_) => const FormFieldAutoCompletePage(),
    ),
    _d(
      datePicker,
      'PlexDatePickerWidget',
      'Inputs',
      'inputs',
      'Compact date picker',
      Icons.calendar_today,
      (_) => const DatePickerWidgetPage(),
    ),
    _d(
      selectionLists,
      'Selection lists',
      'Inputs',
      'inputs',
      'Selection and bottom sheets',
      Icons.list_alt,
      (_) => const SelectionListsPage(),
    ),
    _d(
      forms,
      'Forms',
      'Forms',
      'forms',
      'Form widgets overview',
      Icons.assignment_outlined,
      (_) => const GroupOverviewPage(groupId: 'forms'),
      isGroup: true,
    ),
    _d(
      formWidget,
      'PlexFormWidget',
      'Forms',
      'forms',
      'Model-driven form',
      Icons.dynamic_form,
      (_) => const FormWidgetPage(),
    ),
    _d(
      dataGrid,
      'PlexDataGrid',
      'Tables',
      'tables',
      'Typed enterprise grid',
      Icons.grid_on,
      (_) => const DataGridPage(),
    ),
    _d(
      dataTable,
      'PlexDataTable',
      'Tables',
      'tables',
      'Legacy Material table',
      Icons.table_rows,
      (_) => const DataTablePage(),
    ),
    _d(
      paginatedTable,
      'PlexDataTableWithPages',
      'Tables',
      'tables',
      'Paginated legacy table',
      Icons.auto_awesome_motion,
      (_) => const PaginatedTablePage(),
    ),
    _d(
      navigation,
      'Navigation',
      'Navigation',
      'navigation',
      'Navigation widgets overview',
      Icons.alt_route,
      (_) => const GroupOverviewPage(groupId: 'navigation'),
      isGroup: true,
    ),
    _d(
      appBar,
      'PlexAppBar',
      'Navigation',
      'navigation',
      'Custom app bar',
      Icons.web_asset,
      (_) => const AppBarPage(),
    ),
    _d(
      navigationRail,
      'PlexNavigationRail',
      'Navigation',
      'navigation',
      'Side navigation rail',
      Icons.view_sidebar_outlined,
      (_) => const NavigationRailPage(),
    ),
    _d(
      highlight,
      'PlexHighlightWidget',
      'Navigation',
      'navigation',
      'Corner highlight badge',
      Icons.brightness_1,
      (_) => const HighlightWidgetPage(),
    ),
    _d(
      layout,
      'Layout',
      'Layout',
      'layout',
      'Layout widgets overview',
      Icons.dashboard_customize_outlined,
      (_) => const GroupOverviewPage(groupId: 'layout'),
      isGroup: true,
    ),
    _d(
      card,
      'PlexCard',
      'Layout',
      'layout',
      'Material card',
      Icons.crop_portrait,
      (_) => const CardPage(),
    ),
    _d(
      glassCard,
      'PlexCardGlassEffect',
      'Layout',
      'layout',
      'Frosted glass card',
      Icons.blur_on,
      (_) => const GlassCardPage(),
    ),
    _d(
      background,
      'PlexBackground',
      'Layout',
      'layout',
      'neoGlass background',
      Icons.wallpaper,
      (_) => const BackgroundPage(),
    ),
    _d(
      spacing,
      'Spacing specimens',
      'Layout',
      'layout',
      'Dim, font, and radius tokens',
      Icons.space_bar,
      (_) => const SpacingSpecimensPage(),
    ),
    _d(
      feedback,
      'Feedback',
      'Feedback',
      'feedback',
      'Feedback widgets overview',
      Icons.feedback_outlined,
      (_) => const GroupOverviewPage(groupId: 'feedback'),
      isGroup: true,
    ),
    _d(
      infoSheet,
      'PlexInfoSheet',
      'Feedback',
      'feedback',
      'Info bottom sheet',
      Icons.call_to_action_outlined,
      (_) => const InfoSheetPage(),
    ),
    _d(
      infoDialog,
      'PlexInfoDialog',
      'Feedback',
      'feedback',
      'Info dialog',
      Icons.chat_bubble_outline,
      (_) => const InfoDialogPage(),
    ),
    _d(
      toasts,
      'Toasts',
      'Feedback',
      'feedback',
      'Toast and snackbar helpers',
      Icons.notifications_none,
      (_) => const ToastsPage(),
    ),
    _d(
      loading,
      'Loading',
      'Loading',
      'loading',
      'Loading widgets overview',
      Icons.hourglass_empty,
      (_) => const GroupOverviewPage(groupId: 'loading'),
      isGroup: true,
    ),
    _d(
      loaderV1,
      'PlexLoaderV1',
      'Loading',
      'loading',
      'Three-arc spinner',
      Icons.timelapse,
      (_) => const LoaderV1Page(),
    ),
    _d(
      loaderV2,
      'PlexLoaderV2',
      'Loading',
      'loading',
      'Lottie loader',
      Icons.motion_photos_on,
      (_) => const LoaderV2Page(),
    ),
    _d(
      shimmer,
      'PlexShimmer',
      'Loading',
      'loading',
      'Shimmer placeholders',
      Icons.gradient,
      (_) => const ShimmerPage(),
    ),
    _d(
      screenLoading,
      'PlexScreen loading',
      'Loading',
      'loading',
      'Screen loading overlay',
      Icons.layers,
      (_) => const FormLoadingPage(),
    ),
    _d(
      media,
      'Media',
      'Media',
      'media',
      'Media widgets overview',
      Icons.perm_media_outlined,
      (_) => const GroupOverviewPage(groupId: 'media'),
      isGroup: true,
    ),
    _d(
      networkImage,
      'PlexNetworkImage',
      'Media',
      'media',
      'Cached network image',
      Icons.image_outlined,
      (_) => const NetworkImagePage(),
    ),
    _d(
      gantt,
      'PlexChartGant',
      'Media',
      'media',
      'Gantt chart',
      Icons.view_timeline_outlined,
      (_) => const GanttPage(),
    ),
    _d(
      scanner,
      'PlexScanner',
      'Media',
      'media',
      'QR and barcode scanner',
      Icons.qr_code_scanner,
      (_) => const ScannerPage(),
    ),
    _d(
      state,
      'State',
      'State',
      'state',
      'State widgets overview',
      Icons.bolt_outlined,
      (_) => const GroupOverviewPage(groupId: 'state'),
      isGroup: true,
    ),
    _d(
      plexWidget,
      'PlexWidget',
      'State',
      'state',
      'Controller-driven rebuilds',
      Icons.sync,
      (_) => const PlexWidgetPage(),
    ),
    _d(
      plexRx,
      'PlexRx',
      'State',
      'state',
      'Observable values',
      Icons.podcasts,
      (_) => const PlexRxPage(),
    ),
    _d(
      shell,
      'Shell',
      'Shell',
      'shell',
      'App shell overview',
      Icons.web_asset_outlined,
      (_) => const GroupOverviewPage(groupId: 'shell'),
      isGroup: true,
    ),
    _d(
      dashboardChrome,
      'Dashboard chrome',
      'Shell',
      'shell',
      'Rail, profile capsule, loading',
      Icons.space_dashboard_outlined,
      (_) => const DashboardChromePage(),
    ),
    _d(
      externalRoute,
      'External route',
      'Shell',
      'shell',
      'Stacked dashboard route',
      Icons.open_in_new,
      (_) => const ExternalRoutePage(),
    ),
    _d(
      notifications,
      'Notifications',
      'Shell',
      'shell',
      'Dashboard notifications',
      Icons.notifications_outlined,
      (_) => const NotificationsPage(),
    ),
    _d(
      platformDi,
      'Dependency injection',
      'Shell',
      'shell',
      'Tagged singleton lookup',
      Icons.hub_outlined,
      (_) => const PlatformDiPage(),
    ),
    _d(
      legacy,
      'Legacy',
      'Legacy',
      'legacy',
      'Deprecated widgets overview',
      Icons.history,
      (_) => const GroupOverviewPage(groupId: 'legacy'),
      isGroup: true,
    ),
    _d(
      advanceTable,
      'PlexAdvanceDataTable',
      'Legacy',
      'legacy',
      'Deprecated Syncfusion table',
      Icons.table_view,
      (_) => const AdvanceDataTablePage(),
    ),
    _d(
      inputWidget,
      'PlexInputWidget',
      'Legacy',
      'legacy',
      'Deprecated input widget',
      Icons.input,
      (_) => const InputWidgetPage(),
    ),
  ];

  static List<PlexRoute> dashboardScreens() {
    return destinations
        .map(
          (GalleryDestination d) => PlexRoute(
            route: d.route,
            title: d.title,
            shortTitle: d.shortTitle ?? d.title,
            category: d.group,
            logo: Icon(d.icon),
            external: d.external,
            screen: (BuildContext context, {dynamic data}) =>
                d.builder(context),
          ),
        )
        .toList();
  }

  static List<PlexRoute> stackedPages() {
    return <PlexRoute>[
      PlexRoute(
        route: externalDemo,
        title: 'External demo',
        screen: (BuildContext context, {dynamic data}) =>
            const ExternalDemoPage(),
      ),
    ];
  }
}

GalleryDestination _d(
  String route,
  String title,
  String group,
  String groupId,
  String description,
  IconData icon,
  WidgetBuilder builder, {
  String? shortTitle,
  bool isGroup = false,
}) {
  return GalleryDestination(
    route: route,
    title: title,
    shortTitle: shortTitle,
    group: group,
    groupId: groupId,
    description: description,
    icon: icon,
    builder: builder,
    isGroup: isGroup,
  );
}

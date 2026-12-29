import 'package:material_ui/material_ui.dart';
import 'package:plex/plex_widget.dart';
import 'package:plex/plex_widgets/loading/plex_loader_v1.dart';
import 'package:plex/plex_widgets/loading/plex_loader_v2.dart';
import 'package:plex/plex_widgets/loading/plex_loading_enum.dart';

/// Lightweight view widget used with [PlexViewViewModel].
abstract class PlexView extends StatefulWidget {
  const PlexView({super.key, this.loadingBackground = const Color(0x80000000)});

  final Color loadingBackground;
}

/// State for [PlexView] with loading helpers.
abstract class PlexViewState<T extends PlexView> extends State<T> {
  final _loadingController = PlexWidgetController();

  PlexLoadingEnum loadingType() => PlexLoadingEnum.version2;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        buildBody(),
        PlexWidget(
          controller: _loadingController,
          createWidget: (context, data) {
            if (data == true) {
              return Container(
                color: widget.loadingBackground,
                child: Center(
                  child: loadingType() == PlexLoadingEnum.version1
                      ? const PlexLoaderV1()
                      : const PlexLoaderV2(),
                ),
              );
            }
            return Container();
          },
        ),
      ],
    );
  }

  Widget buildBody();

  var _loadingCount = 0;

  bool isLoading() => _loadingCount > 0;

  void showLoading() {
    _loadingCount++;
    if (!mounted) return;
    _loadingController.setValue(_loadingCount > 0);
  }

  void hideLoading({bool force = false}) {
    if (force) _loadingCount = 0;
    if (_loadingCount > 0) _loadingCount--;
    if (!mounted) return;
    _loadingController.setValue(_loadingCount > 0);
  }
}

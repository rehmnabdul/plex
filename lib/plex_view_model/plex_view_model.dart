import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:plex/plex_screens/plex_screen.dart';
import 'package:plex/plex_screens/plex_view.dart';

///When extend PlexViewModel use your PlexScreen and PlexState like this:
///class MyViewModel extends PlexViewModel&lt;MyPlexScreen, MyPlexScreenState&gt; {
///}
class PlexViewModel<Sc extends PlexScreen, St extends PlexState<Sc>> {
  St? _state;

  ///The State of Screen ()
  St? get state {
    if (_state?.mounted == true) {
      return _state;
    }
    if (_state == null) {
      Exception("----------State not initialized----------")
          .printError(info: 'plex_view_model.dart');
    } else if (_state != null && _state?.mounted == false) {
      Exception("----------State not not mounted----------")
          .printError(info: 'plex_view_model.dart');
    }
    return null;
  }

  BuildContext? get context {
    return state?.context;
  }

  ///Set the State of Screen on Init
  void setState(St state) => _state = state;

  void showLoading() {
    state?.showLoading();
  }

  void hideLoading() {
    state?.hideLoading();
  }

  bool isLoading() {
    return state?.isLoading() ?? false;
  }

  @Deprecated(
    "Use context.showMessage() or context.showMessageDelayed() instead which has more options and customizations available",
  )
  void toast(String message) {
    state?.toast(message);
  }

  @Deprecated(
    "Use context.showMessage() or context.showMessageDelayed() instead which has more options and customizations available",
  )
  Future<void>? toastDelayed(String message) {
    return state?.toastDelayed(message);
  }
}

/// View-model bound to a [PlexView] and its [PlexViewState].
class PlexViewViewModel<Sc extends PlexView, St extends PlexViewState<Sc>> {
  St? _state;

  ///The State of Screen ()
  St? get state {
    if (_state?.mounted == true) {
      return _state;
    }
    if (_state == null) {
      Exception("----------State not initialized----------")
          .printError(info: 'plex_view_model.dart');
    } else if (_state != null && _state?.mounted == false) {
      Exception("----------State not not mounted----------")
          .printError(info: 'plex_view_model.dart');
    }
    return null;
  }

  BuildContext? get context {
    return state?.context;
  }

  ///Set the State of Screen on Init
  void setState(St state) => _state = state;

  void showLoading() {
    state?.showLoading();
  }

  void hideLoading() {
    state?.hideLoading();
  }

  bool isLoading() {
    return state?.isLoading() ?? false;
  }
}

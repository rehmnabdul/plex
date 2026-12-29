import 'package:flutter/foundation.dart';
import 'package:plex/src/plex_signal_r_backend.dart';
import 'package:plex/src/plex_signal_r_web.dart'
    if (dart.library.io) 'package:plex/src/plex_signal_r_io.dart';

/// Named SignalR hub method and its client callback.
class PlexSignalRMethod {
  final String name;
  final Function(List<Object?>? arguments) on;

  PlexSignalRMethod(this.name, this.on);
}

/// Connection settings for [PlexSignalR].
class PlexSignalRConfig {
  final String serverUrl;
  final String hub;
  final List<PlexSignalRMethod>? remoteMethods;

  final Function(Exception? error)? onClose;
  final Function(Exception? error)? onConnecting;

  const PlexSignalRConfig(
    this.serverUrl,
    this.hub, {
    this.remoteMethods,
    this.onClose,
    this.onConnecting,
  });
}

/// Singleton SignalR client used by Plex apps.
class PlexSignalR {
  static PlexSignalR? _instance;
  static PlexSignalRConfig? _config;

  static PlexSignalR get instance {
    if (_instance == null) {
      if (_config == null) {
        throw Exception(
          "\n\nPlease first initialize the configurations\n => PlexSignalR.config = PlexSignalRConfig(...);\n",
        );
      }
      _instance = PlexSignalR._(config: _config!);
    }
    return _instance!;
  }

  static set config(PlexSignalRConfig config) => _config = config;

  static PlexSignalRConfig get config => _config!;

  late final PlexSignalRBackend _backend;

  PlexSignalR._({required PlexSignalRConfig config}) {
    _backend = createPlexSignalRBackend(config);
  }

  Future<void> start() async {
    try {
      await _backend.start();
    } catch (e) {
      debugPrint("Connecting...\n$e");
      await Future.delayed(Duration(milliseconds: 5000));
      start();
    }
  }

  Future<Object?> invoke(String name, List<Object>? arguments) {
    return _backend.invoke(name, arguments);
  }
}

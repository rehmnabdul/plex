import 'package:flutter/foundation.dart';
import 'package:plex/plex_signal_r/plex_signal_r.dart';
import 'package:plex/src/plex_signal_r_backend.dart';
import 'package:signalr_netcore/hub_connection.dart';
import 'package:signalr_netcore/hub_connection_builder.dart';

/// Creates the IO SignalR backend backed by `signalr_netcore`.
PlexSignalRBackend createPlexSignalRBackend(PlexSignalRConfig config) {
  return PlexSignalRIoBackend(config);
}

/// IO SignalR transport using `signalr_netcore`.
class PlexSignalRIoBackend implements PlexSignalRBackend {
  PlexSignalRIoBackend(PlexSignalRConfig config) {
    _hubConnection = HubConnectionBuilder()
        .withUrl('${config.serverUrl}/${config.hub}')
        .build();
    _hubConnection.onreconnecting(({error}) {
      config.onConnecting?.call(error);
    });
    _hubConnection.onreconnected(({connectionId}) {
      debugPrint('Connected: $connectionId');
    });
    _hubConnection.onclose(({error}) {
      config.onClose?.call(error);
    });
    for (final PlexSignalRMethod remoteMethod
        in config.remoteMethods ?? <PlexSignalRMethod>[]) {
      _hubConnection.on(remoteMethod.name, (List<Object?>? arguments) {
        remoteMethod.on(arguments);
      });
    }
  }

  late final HubConnection _hubConnection;

  @override
  Future<void> start() {
    return _hubConnection.start() ?? Future<void>.value();
  }

  @override
  Future<Object?> invoke(String name, List<Object>? arguments) {
    return _hubConnection.invoke(name, args: arguments);
  }
}

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:plex/plex_signal_r/plex_signal_r.dart';
import 'package:plex/src/plex_signal_r_backend.dart';
import 'package:plex/src/plex_signal_r_protocol.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Creates the web/WASM SignalR backend.
PlexSignalRBackend createPlexSignalRBackend(PlexSignalRConfig config) {
  return PlexSignalRWebBackend(config);
}

/// Web SignalR transport using negotiate + JSON WebSockets.
class PlexSignalRWebBackend implements PlexSignalRBackend {
  PlexSignalRWebBackend(this._config);

  final PlexSignalRConfig _config;
  final Map<String, Completer<Object?>> _pendingInvokes =
      <String, Completer<Object?>>{};
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _pingTimer;
  Completer<void>? _handshake;
  int _invocationSeq = 0;
  bool _started = false;

  String get _hubUrl => '${_config.serverUrl}/${_config.hub}';

  @override
  Future<void> start() async {
    if (_started) {
      return;
    }
    _config.onConnecting?.call(null);
    final String connectionToken = await _negotiate();
    final WebSocketChannel channel = WebSocketChannel.connect(
      Uri.parse(plexSignalRWebSocketUrl(_hubUrl, connectionToken)),
    );
    _channel = channel;
    _handshake = Completer<void>();
    _subscription = channel.stream.listen(
      _onMessage,
      onError: (Object error) {
        _failAll(Exception(error.toString()));
        _config.onClose?.call(Exception(error.toString()));
      },
      onDone: () {
        _failAll(Exception('SignalR connection closed'));
        _config.onClose?.call(null);
      },
    );
    channel.sink.add(encodePlexSignalRHandshake());
    await _handshake!.future.timeout(const Duration(seconds: 15));
    _started = true;
    _pingTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      _channel?.sink.add(encodePlexSignalRPing());
    });
    debugPrint('Connected: $connectionToken');
  }

  @override
  Future<Object?> invoke(String name, List<Object>? arguments) {
    if (!_started || _channel == null) {
      throw Exception('SignalR connection is not started');
    }
    final String invocationId = '${_invocationSeq++}';
    final Completer<Object?> completer = Completer<Object?>();
    _pendingInvokes[invocationId] = completer;
    _channel!.sink.add(
      encodePlexSignalRInvocation(
        invocationId: invocationId,
        target: name,
        arguments: arguments,
      ),
    );
    return completer.future;
  }

  Future<String> _negotiate() async {
    final http.Response response = await http.post(
      Uri.parse(plexSignalRNegotiateUrl(_hubUrl)),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'SignalR negotiate failed with status ${response.statusCode}',
      );
    }
    final Object? decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw Exception('SignalR negotiate returned an invalid payload');
    }
    final Object? token = decoded['connectionToken'] ?? decoded['connectionId'];
    if (token is! String || token.isEmpty) {
      throw Exception('SignalR negotiate did not return a connection token');
    }
    return token;
  }

  void _onMessage(dynamic message) {
    final String payload = message is String ? message : utf8.decode(message);
    for (final String record in splitPlexSignalRRecords(payload)) {
      final Object? decoded = jsonDecode(record);
      if (decoded is! Map) {
        continue;
      }
      final Map<dynamic, dynamic> json = decoded;
      if (_handshake != null && !_handshake!.isCompleted) {
        final Object? error = json['error'];
        if (error != null) {
          _handshake!.completeError(Exception(error.toString()));
        } else {
          _handshake!.complete();
        }
        continue;
      }
      final Object? type = json['type'];
      if (type == 1) {
        _dispatchRemote(json);
      } else if (type == 3) {
        _completeInvoke(json);
      } else if (type == 7) {
        final Object? error = json['error'];
        _config.onClose?.call(
          error == null ? null : Exception(error.toString()),
        );
      }
    }
  }

  void _dispatchRemote(Map<dynamic, dynamic> json) {
    final Object? target = json['target'];
    if (target is! String) {
      return;
    }
    final Object? rawArgs = json['arguments'];
    final List<Object?>? arguments = rawArgs is List
        ? rawArgs.cast<Object?>()
        : null;
    for (final PlexSignalRMethod method
        in _config.remoteMethods ?? <PlexSignalRMethod>[]) {
      if (method.name == target) {
        method.on(arguments);
      }
    }
  }

  void _completeInvoke(Map<dynamic, dynamic> json) {
    final Object? invocationId = json['invocationId'];
    if (invocationId is! String) {
      return;
    }
    final Completer<Object?>? completer = _pendingInvokes.remove(invocationId);
    if (completer == null || completer.isCompleted) {
      return;
    }
    final Object? error = json['error'];
    if (error != null) {
      completer.completeError(Exception(error.toString()));
      return;
    }
    completer.complete(json['result']);
  }

  void _failAll(Exception error) {
    _started = false;
    _pingTimer?.cancel();
    _subscription?.cancel();
    if (_handshake != null && !_handshake!.isCompleted) {
      _handshake!.completeError(error);
    }
    for (final Completer<Object?> completer in _pendingInvokes.values) {
      if (!completer.isCompleted) {
        completer.completeError(error);
      }
    }
    _pendingInvokes.clear();
  }
}

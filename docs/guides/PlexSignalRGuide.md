# Plex SignalR

`PlexSignalR` is the singleton hub client. Native IO uses `signalr_netcore`. Web and WASM use a JSON WebSocket client.

## Import

```dart
import 'package:plex/plex_signal_r/plex_signal_r.dart';
```

## Configure and start

Set `PlexSignalR.config` before reading `PlexSignalR.instance`.

```dart
PlexSignalR.config = PlexSignalRConfig(
  'https://server.example.com:443',
  'hubPath',
  remoteMethods: [
    PlexSignalRMethod('OnEvent', (args) {
      // handle payload
    }),
  ],
  onConnecting: (error) {},
  onClose: (error) {},
);

await PlexSignalR.instance.start();
```

`start()` retries after a short delay when the first connect throws.

## Invoke a hub method

```dart
final result = await PlexSignalR.instance.invoke('SendMessage', ['hello']);
```

## Lifecycle

Configure once during app initialization. Recreating the process requires setting `config` again before `instance`.

## Gotchas

- Reading `instance` before `config` throws.
- Keep hub method names identical to the server contract.
- Web support is the JSON WebSocket client, not the native SignalR package.

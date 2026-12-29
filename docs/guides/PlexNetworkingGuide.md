# Plex networking

`PlexNetworking` is the HTTP client. `PlexCalls` is the thinner wrapper that returns `PlexApiResult`.

JSON GET/POST/PUT/DELETE, file download to disk, and in-memory `downloadBytes` are supported. HTTP 2xx is success. An empty body becomes `null`.

## Import

```dart
import 'dart:typed_data';
import 'package:plex/plex_networking/plex_api_calls.dart';
import 'package:plex/plex_networking/plex_networking.dart';
```

## Initialize `PlexCalls`

```dart
PlexCalls.instance.setBaseUrl('https://api.example.com');
PlexCalls.instance.setHeadersCallback(() async {
  return {'Authorization': 'Bearer $token'};
});
```

Call this from `onInitializationComplete` or before the first request.

## JSON requests

```dart
final PlexApiResult result = await PlexCalls.instance.get(
  '/api/users',
  queryParams: {'page': 1},
);

if (result.success) {
  final data = result.data; // decoded JSON, string, or null
} else {
  // result.code, result.message
}
```

`post`, `put`, and `delete` accept `body`, `queryParams`, `headers`, and optional `formData`. Set `useFullUrl: true` to skip the base URL.

## Download to disk

```dart
await PlexCalls.instance.downloadFile(
  '/api/files/report.pdf',
  filename: 'report.pdf',
  onProgressUpdate: (downloaded, percentage, file) {
    if (file != null) {
      // saved under the app documents directory
    }
  },
);
```

## Download bytes

```dart
final PlexApiResult result = await PlexCalls.instance.downloadBytes(
  '/api/files/report.pdf',
);

if (result.success) {
  final bytes = result.data as Uint8List;
}
```

Use `PlexNetworking.instance.downloadBytes(...)` if you prefer `PlexSuccess` / `PlexError`.

## Direct `PlexNetworking`

```dart
PlexNetworking.instance.setBasePath('https://api.example.com');
final response = await PlexNetworking.instance.get('/api/users');
if (response is PlexSuccess) {
  // response.code, response.response
} else if (response is PlexError) {
  // response.code, response.message
}
```

`allowBadCertificateForHTTPS()` is for development only.

## Gotchas

- Check connectivity before long downloads. Offline GET/POST returns a Plex error rather than throwing.
- `downloadFile` writes through `file_saver`. On 1.0.8 that package uses `fileExtension`.
- Do not log tokens from `setHeadersCallback`.

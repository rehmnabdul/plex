import 'dart:convert';

/// ASCII record separator used by the SignalR JSON hub protocol.
const String plexSignalRRecordSeparator = '\u001e';

/// Splits a SignalR text payload into JSON records.
List<String> splitPlexSignalRRecords(String input) {
  if (input.isEmpty) {
    return <String>[];
  }
  final List<String> parts = input.split(plexSignalRRecordSeparator);
  if (parts.isNotEmpty && parts.last.isEmpty) {
    parts.removeLast();
  }
  return parts.where((String part) => part.isNotEmpty).toList();
}

/// Encodes one SignalR JSON record, including the trailing separator.
String encodePlexSignalRRecord(Map<String, Object?> message) {
  return '${jsonEncode(message)}$plexSignalRRecordSeparator';
}

/// Handshake request for the JSON hub protocol.
String encodePlexSignalRHandshake() {
  return encodePlexSignalRRecord(<String, Object?>{
    'protocol': 'json',
    'version': 1,
  });
}

/// Keepalive ping frame.
String encodePlexSignalRPing() {
  return encodePlexSignalRRecord(<String, Object?>{'type': 6});
}

/// Client-to-server hub invocation.
String encodePlexSignalRInvocation({
  required String invocationId,
  required String target,
  List<Object?>? arguments,
}) {
  return encodePlexSignalRRecord(<String, Object?>{
    'type': 1,
    'invocationId': invocationId,
    'target': target,
    'arguments': arguments ?? <Object?>[],
  });
}

/// Converts an `http`/`https` hub URL to `ws`/`wss`.
String plexSignalRWebSocketUrl(String hubUrl, String connectionToken) {
  final String wsUrl = hubUrl.replaceFirst('http', 'ws');
  final String separator = wsUrl.contains('?') ? '&' : '?';
  return '$wsUrl${separator}id=${Uri.encodeQueryComponent(connectionToken)}';
}

/// Negotiate endpoint for a hub URL.
String plexSignalRNegotiateUrl(String hubUrl) {
  final String separator = hubUrl.contains('?') ? '&' : '?';
  return '$hubUrl${separator}negotiateVersion=1';
}

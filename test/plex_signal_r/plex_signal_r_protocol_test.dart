import 'package:flutter_test/flutter_test.dart';
import 'package:plex/src/plex_signal_r_protocol.dart';

void main() {
  test('splitPlexSignalRRecords returns JSON payloads without separators', () {
    const String payload =
        '{"protocol":"json","version":1}\u001e{"type":6}\u001e';
    expect(splitPlexSignalRRecords(payload), <String>[
      '{"protocol":"json","version":1}',
      '{"type":6}',
    ]);
  });

  test('encodePlexSignalRHandshake writes a JSON protocol record', () {
    expect(
      encodePlexSignalRHandshake(),
      '{"protocol":"json","version":1}\u001e',
    );
  });

  test('encodePlexSignalRInvocation includes target and arguments', () {
    expect(
      encodePlexSignalRInvocation(
        invocationId: '7',
        target: 'JoinGroup',
        arguments: <Object?>['FL1'],
      ),
      '{"type":1,"invocationId":"7","target":"JoinGroup","arguments":["FL1"]}\u001e',
    );
  });

  test('plexSignalRWebSocketUrl converts https hubs and appends the token', () {
    expect(
      plexSignalRWebSocketUrl('https://example.test/hubs/chat', 'abc 1'),
      'wss://example.test/hubs/chat?id=abc+1',
    );
  });

  test('plexSignalRNegotiateUrl adds negotiateVersion', () {
    expect(
      plexSignalRNegotiateUrl('https://example.test/hubs/chat'),
      'https://example.test/hubs/chat?negotiateVersion=1',
    );
  });
}

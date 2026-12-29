import 'dart:typed_data';

/// Web-safe stand-in for `dart:io` [File].
class File {
  File(this.path);

  final String path;

  File get absolute => this;

  Future<File> writeAsBytes(List<int> bytes, {bool flush = false}) async {
    return this;
  }

  Future<Uint8List> readAsBytes() async => Uint8List(0);
}

/// Web-safe stand-in for `dart:io` [SocketException].
class SocketException implements Exception {
  SocketException([this.message = '']);

  final String message;

  @override
  String toString() => 'SocketException: $message';
}

class SecurityContext {}

class X509Certificate {}

class HttpClient {
  bool Function(X509Certificate cert, String host, int port)?
  badCertificateCallback;
}

class HttpOverrides {
  static HttpOverrides? global;

  HttpClient createHttpClient(SecurityContext? context) => HttpClient();
}

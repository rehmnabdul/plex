import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:plex/plex_compat/plex_fs.dart';
import 'package:plex/plex_compat/plex_io.dart';

/// Result of a [PlexCalls] request, including status, message, and payload.
class PlexApiResult {
  final bool success;
  final int code;
  final String message;
  bool isLastPage;
  final dynamic data;

  PlexApiResult(
    this.success,
    this.code,
    this.message,
    this.data, {
    this.isLastPage = false,
  });
}

/// Base type for a [PlexNetworking] success or error response.
class PlexApiResponse<T> {}

/// Successful [PlexNetworking] response with a decoded body or raw bytes.
class PlexSuccess<T> extends PlexApiResponse<T> {
  late int code;
  late dynamic response;

  PlexSuccess(String? body, this.code) {
    if (body == null || body == "") {
      response = null;
    } else {
      try {
        response = jsonDecode(body);
      } catch (e) {
        response = body.toString();
      }
    }
  }

  PlexSuccess.bytes(Uint8List bytes, this.code) {
    response = bytes;
  }
}

/// Failed [PlexNetworking] response with an HTTP or client error code.
class PlexError<T> extends PlexApiResponse<T> {
  int code;
  String message;

  PlexError(this.code, this.message);
}

/// HTTP overrides that accept otherwise invalid TLS certificates.
class AppHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (
        X509Certificate cert,
        String host,
        int port,
      ) => true;
  }
}

/// Shared HTTP client used by [PlexCalls] for JSON, multipart, and downloads.
class PlexNetworking {
  static PlexNetworking instance = PlexNetworking._();

  String _apiUrl() {
    if (_basePath == null) throw Exception("Server Base Url is not provided");
    return _basePath!;
  }

  ///Optional [basePath]
  /// If you do not set a base path, pass a complete [url] to [get], [post], and `downloadFile`.
  void setBasePath(String? basePath) {
    _basePath = basePath;
  }

  String? _basePath;

  PlexNetworking._();

  ///Call this method to allow bad https certificate and manually verify them.
  ///If you trust your API server and it's certificate you can override the HTTPS system check
  void allowBadCertificateForHTTPS({HttpOverrides? customOverrides}) {
    HttpOverrides.global = customOverrides ?? AppHttpOverrides();
  }

  Future<bool> isNetworkAvailable() async {
    try {
      var connectivityResult = await (Connectivity().checkConnectivity());
      if (connectivityResult[0] == ConnectivityResult.mobile ||
          connectivityResult[0] == ConnectivityResult.wifi ||
          connectivityResult[0] == ConnectivityResult.ethernet ||
          connectivityResult[0] == ConnectivityResult.bluetooth ||
          connectivityResult[0] == ConnectivityResult.vpn) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return true;
    }
  }

  final _noNetwork = PlexError(5001, 'Network not available');
  final _connectionFailed = PlexError(
    5002,
    'Network Available But Unable To Connect With Server',
  );

  ///Override this callback to always attach headers in the request i.e. UserId, AuthToken etc.
  Future<Map<String, String>> Function()? addHeaders;

  bool _isValidUrl(String url) {
    try {
      return Uri.parse(url).scheme.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  Future<PlexApiResponse> get(
    String url, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
  }) async {
    if (await isNetworkAvailable() == false) {
      return _noNetwork;
    }

    if (query != null && query.isNotEmpty) {
      url += "?";
      query.forEach((key, value) {
        url += "$key=$value&";
      });
      url = url.substring(0, url.length - 1);
    }

    var currentHeaders = <String, String>{};

    if (addHeaders != null) {
      var constHeaders = await addHeaders!.call();
      currentHeaders.addAll(constHeaders);
    }

    if (headers != null) {
      currentHeaders.addAll(headers);
    }

    if (!currentHeaders.containsKey("Content-Type")) {
      currentHeaders["Content-Type"] = "application/json";
    }

    try {
      var startTime = DateTime.now();
      var uri = Uri.parse(_isValidUrl(url) ? url : _apiUrl() + url);
      if (kDebugMode) debugPrint("Started: ${uri.toString()}");

      var data = await http.get(uri, headers: currentHeaders);
      var diffInMillis = DateTime.now().difference(startTime).inMilliseconds;
      if (kDebugMode) {
        debugPrint(
          "Completed: ${data.statusCode}: ${uri.toString()} in ${diffInMillis}ms",
        );
      }
      if (data.statusCode.toString().startsWith("2")) {
        return PlexSuccess(data.body, data.statusCode);
      } else {
        if (data.body.isEmpty) {
          return PlexError(data.statusCode, data.reasonPhrase ?? data.body);
        }
        return PlexError(data.statusCode, data.body);
      }
    } catch (e) {
      if (e is SocketException) {
        return _connectionFailed;
      }
      if (kDebugMode) debugPrint("Error: ${e.toString()}");
      return PlexError(400, e.toString());
    }
  }

  Future<PlexApiResponse> post(
    String url, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    Map<String, dynamic>? formData,
    dynamic body,
  }) async {
    if (await isNetworkAvailable() == false) {
      return _noNetwork;
    }

    if (query?.isNotEmpty == true) {
      url += "?";
      query?.forEach((key, value) {
        url += "$key=$value&";
      });
      url = url.substring(0, url.length - 1);
    }

    var currentHeaders = <String, String>{};

    if (addHeaders != null) {
      var constHeaders = await addHeaders!.call();
      currentHeaders.addAll(constHeaders);
    }

    if (headers != null) {
      currentHeaders.addAll(headers);
    }

    if (formData == null && !currentHeaders.containsKey("Content-Type")) {
      currentHeaders["Content-Type"] = "application/json";
    }

    try {
      var startTime = DateTime.now();
      var uri = Uri.parse(_isValidUrl(url) ? url : _apiUrl() + url);
      if (kDebugMode) debugPrint("Started: ${uri.toString()}");

      late http.Response data;
      if (formData != null) {
        data = await http.post(uri, headers: currentHeaders, body: formData);
      } else if (body != null) {
        data = await http.post(
          uri,
          headers: currentHeaders,
          body: jsonEncode(body),
        );
      } else {
        data = await http.post(uri, headers: currentHeaders, body: null);
      }

      var diffInMillis = DateTime.now().difference(startTime).inMilliseconds;
      if (kDebugMode) {
        debugPrint(
          "Completed: ${data.statusCode}: ${uri.toString()} in ${diffInMillis}ms",
        );
      }
      if (data.statusCode.toString().startsWith("2")) {
        return PlexSuccess(data.body, data.statusCode);
      } else {
        if (data.body.isEmpty) {
          return PlexError(data.statusCode, data.reasonPhrase ?? data.body);
        }
        return PlexError(data.statusCode, data.body);
      }
    } catch (e) {
      if (e is SocketException) {
        return _connectionFailed;
      }
      if (kDebugMode) debugPrint("Error: ${e.toString()}");
      return PlexError(400, e.toString());
    }
  }

  Future<PlexApiResponse> put(
    String url, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    Map<String, dynamic>? formData,
    dynamic body,
  }) async {
    if (await isNetworkAvailable() == false) {
      return _noNetwork;
    }

    if (query?.isNotEmpty == true) {
      url += "?";
      query?.forEach((key, value) {
        url += "$key=$value&";
      });
      url = url.substring(0, url.length - 1);
    }

    var currentHeaders = <String, String>{};

    if (addHeaders != null) {
      var constHeaders = await addHeaders!.call();
      currentHeaders.addAll(constHeaders);
    }

    if (headers != null) {
      currentHeaders.addAll(headers);
    }

    if (formData == null && !currentHeaders.containsKey("Content-Type")) {
      currentHeaders["Content-Type"] = "application/json";
    }

    try {
      var startTime = DateTime.now();
      var uri = Uri.parse(_isValidUrl(url) ? url : _apiUrl() + url);
      if (kDebugMode) debugPrint("Started: ${uri.toString()}");

      late http.Response data;
      if (formData != null) {
        data = await http.put(uri, headers: currentHeaders, body: formData);
      } else if (body != null) {
        data = await http.put(
          uri,
          headers: currentHeaders,
          body: jsonEncode(body),
        );
      } else {
        data = await http.put(uri, headers: currentHeaders, body: null);
      }

      var diffInMillis = DateTime.now().difference(startTime).inMilliseconds;
      if (kDebugMode) {
        debugPrint(
          "Completed: ${data.statusCode}: ${uri.toString()} in ${diffInMillis}ms",
        );
      }
      if (data.statusCode.toString().startsWith("2")) {
        return PlexSuccess(data.body, data.statusCode);
      } else {
        if (data.body.isEmpty) {
          return PlexError(data.statusCode, data.reasonPhrase ?? data.body);
        }
        return PlexError(data.statusCode, data.body);
      }
    } catch (e) {
      if (e is SocketException) {
        return _connectionFailed;
      }
      if (kDebugMode) debugPrint("Error: ${e.toString()}");
      return PlexError(400, e.toString());
    }
  }

  Future<PlexApiResponse> postMultipart(
    String url, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    required Map<String, String> formData,
    required Map<String, File> files,
  }) async {
    if (await isNetworkAvailable() == false) {
      return _noNetwork;
    }

    if (query?.isNotEmpty == true) {
      url += "?";
      query?.forEach((key, value) {
        url += "${Uri.encodeComponent(key)}=${Uri.encodeComponent(value)}&";
      });
      url = url.substring(0, url.length - 1);
    }

    var currentHeaders = <String, String>{};

    if (addHeaders != null) {
      var constHeaders = await addHeaders!.call();
      currentHeaders.addAll(constHeaders);
    }

    if (headers != null) {
      currentHeaders.addAll(headers);
    }

    if (!currentHeaders.containsKey("Content-Type")) {
      currentHeaders["Content-Type"] = "application/json";
    }

    try {
      var startTime = DateTime.now();
      var uri = Uri.parse(_isValidUrl(url) ? url : _apiUrl() + url);
      if (kDebugMode) debugPrint("Started: ${uri.toString()}");

      var multipartFiles = List<http.MultipartFile>.empty(growable: true);
      var filesKeys = files.keys.toList();
      for (var i = 0; i < filesKeys.length; i++) {
        var multipart = await http.MultipartFile.fromPath(
          filesKeys[i],
          files[filesKeys[i]]!.path,
        );
        multipartFiles.add(multipart);
      }

      var request = http.MultipartRequest('POST', uri);
      request.headers.addAll(currentHeaders);
      request.fields.addAll(formData);
      request.files.addAll(multipartFiles);

      var data = await request.send();

      var diffInMillis = DateTime.now().difference(startTime).inMilliseconds;
      if (kDebugMode) {
        debugPrint(
          "Completed: ${data.statusCode}: ${uri.toString()} in ${diffInMillis}ms",
        );
      }
      if (data.statusCode.toString().startsWith("2")) {
        var responseBody = await data.stream.transform(utf8.decoder).join();
        return PlexSuccess(responseBody, data.statusCode);
      } else {
        var responseBody = await data.stream.transform(utf8.decoder).join();
        if (responseBody.isEmpty) {
          return PlexError(data.statusCode, data.reasonPhrase ?? responseBody);
        }
        return PlexError(data.statusCode, responseBody);
      }
    } catch (e) {
      if (e is SocketException) {
        return _connectionFailed;
      }
      if (kDebugMode) debugPrint("Error: ${e.toString()}");
      return PlexError(400, e.toString());
    }
  }

  Future<PlexApiResponse> postMultipart2(
    String url, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    required Map<String, String> formData,
    required Map<String, File> files,
  }) async {
    if (await isNetworkAvailable() == false) {
      return _noNetwork;
    }

    /// Construct query parameters if present
    if (query?.isNotEmpty == true) {
      url +=
          "?${query!.entries.map((e) => "${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value.toString())}").join("&")}";
    }

    /// Prepare headers
    var currentHeaders = <String, String>{};

    if (addHeaders != null) {
      var constHeaders = await addHeaders!.call();
      currentHeaders.addAll(constHeaders);
    }

    if (headers != null) {
      currentHeaders.addAll(headers);
    }

    // ✅ Do not manually set Content-Type for multipart requests
    if (kDebugMode) debugPrint("Headers: $currentHeaders");

    try {
      var uri = Uri.parse(_isValidUrl(url) ? url : _apiUrl() + url);
      if (kDebugMode) debugPrint("Started: ${uri.toString()}");

      /// Prepare Multipart Request
      var request = http.MultipartRequest('POST', uri);
      request.headers.addAll(currentHeaders);
      request.fields.addAll(formData);

      /// Attach Files
      for (var entry in files.entries) {
        var multipartFile = await http.MultipartFile.fromPath(
          entry.key,
          entry.value.path,
        );
        request.files.add(multipartFile);
      }

      var streamedResponse = await request.send();

      var responseBody = await streamedResponse.stream
          .transform(utf8.decoder)
          .join();

      if (kDebugMode) {
        debugPrint(
          "Completed: ${streamedResponse.statusCode}: ${responseBody.toString()}",
        );
      }

      /// Handle JSON & Text Responses Correctly
      if (streamedResponse.statusCode.toString().startsWith("2")) {
        try {
          return PlexSuccess(responseBody, streamedResponse.statusCode);

          ///  Return JSON if valid
        } catch (e) {
          return PlexSuccess(responseBody, streamedResponse.statusCode);

          ///  Otherwise, return as plain text
        }
      } else {
        return PlexError(
          streamedResponse.statusCode,
          responseBody.isEmpty
              ? streamedResponse.reasonPhrase ?? "Unknown error"
              : responseBody,
        );
      }
    } catch (e) {
      if (e is SocketException) {
        return _connectionFailed;
      }
      if (kDebugMode) debugPrint("Error: ${e.toString()}");
      return PlexError(400, e.toString());
    }
  }

  /// Downloads binary content from [url] and returns it in memory as [Uint8List].
  ///
  /// Mirrors [get] for URL/query/headers handling but uses [http.Response.bodyBytes]
  /// instead of decoding the response as JSON or text.
  Future<PlexApiResponse> downloadBytes(
    String url, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
  }) async {
    if (await isNetworkAvailable() == false) {
      return _noNetwork;
    }

    if (query != null && query.isNotEmpty) {
      url += "?";
      query.forEach((key, value) {
        url += "$key=$value&";
      });
      url = url.substring(0, url.length - 1);
    }

    var currentHeaders = <String, String>{};

    if (addHeaders != null) {
      var constHeaders = await addHeaders!.call();
      currentHeaders.addAll(constHeaders);
    }

    if (headers != null) {
      currentHeaders.addAll(headers);
    }

    try {
      var startTime = DateTime.now();
      var uri = Uri.parse(_isValidUrl(url) ? url : _apiUrl() + url);
      if (kDebugMode) debugPrint("Started: ${uri.toString()}");

      var data = await http.get(uri, headers: currentHeaders);
      var diffInMillis = DateTime.now().difference(startTime).inMilliseconds;
      if (kDebugMode) {
        debugPrint(
          "Completed: ${data.statusCode}: ${uri.toString()} in ${diffInMillis}ms",
        );
      }
      if (data.statusCode.toString().startsWith("2")) {
        return PlexSuccess.bytes(data.bodyBytes, data.statusCode);
      } else {
        if (data.body.isEmpty) {
          return PlexError(data.statusCode, data.reasonPhrase ?? data.body);
        }
        return PlexError(data.statusCode, data.body);
      }
    } catch (e) {
      if (e is SocketException) {
        return _connectionFailed;
      }
      if (kDebugMode) debugPrint("Error: ${e.toString()}");
      return PlexError(400, e.toString());
    }
  }

  ///[url] will be used as download url for the file
  ///
  ///[filename] will be used as file name for saving the file in app documents directory
  ///
  ///[onProgressUpdate] will be used as callback function
  ///
  ///[onProgressUpdate.downloaded] will return downloaded bytes
  ///
  ///[onProgressUpdate.downloaded] will return -1 bytes if there is an error while downloading
  ///
  ///[onProgressUpdate.percentage] will return download percentage if available else it will return null
  ///
  ///[onProgressUpdate.file] will return download file
  Future downloadFile(
    String url, {
    required String filename,
    required Function(int downloaded, double? percentage, File? file)
    onProgressUpdate,
  }) async {
    if (await isNetworkAvailable() == false) {
      return _noNetwork;
    }

    var httpClient = http.Client();
    var request = http.Request(
      'GET',
      Uri.parse(_isValidUrl(url) ? url : _apiUrl() + url),
    );
    var response = httpClient.send(request);
    String dir = await plexDocumentsPath();

    List<List<int>> chunks = List.empty(growable: true);
    int downloaded = 0;

    response.asStream().listen((http.StreamedResponse r) {
      r.stream.listen(
        cancelOnError: true,
        (List<int> chunk) {
          debugPrint(
            'downloadPercentage: ${r.contentLength != null ? (downloaded / r.contentLength! * 100) : downloaded}',
          );
          onProgressUpdate(
            downloaded,
            r.contentLength != null
                ? (downloaded / r.contentLength! * 100)
                : null,
            null,
          );
          chunks.add(chunk);
          downloaded += chunk.length;
        },
        onDone: () async {
          debugPrint(
            'downloadPercentage: ${r.contentLength != null ? (downloaded / r.contentLength! * 100) : downloaded}',
          );
          onProgressUpdate(
            downloaded,
            r.contentLength != null
                ? (downloaded / r.contentLength! * 100)
                : null,
            null,
          );

          final Uint8List bytes = Uint8List(downloaded);
          int offset = 0;
          for (List<int> chunk in chunks) {
            bytes.setRange(offset, offset + chunk.length, chunk);
            offset += chunk.length;
          }

          File file;
          if (kIsWeb) {
            final int dot = filename.lastIndexOf('.');
            final String name = dot > 0 ? filename.substring(0, dot) : filename;
            final String ext = dot > 0 ? filename.substring(dot + 1) : '';
            final String saved = await FileSaver.instance.saveFile(
              name: name,
              bytes: bytes,
              fileExtension: ext,
              mimeType: MimeType.other,
            );
            file = File(saved);
          } else {
            file = File('$dir/$filename');
            await file.writeAsBytes(bytes);
          }

          onProgressUpdate(
            downloaded,
            r.contentLength != null
                ? (downloaded / r.contentLength! * 100)
                : null,
            file,
          );
        },
        onError: (error) {
          onProgressUpdate(-1, null, null);
        },
      );
    });
  }
}

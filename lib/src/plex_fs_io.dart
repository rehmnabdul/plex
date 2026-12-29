import 'dart:io';

import 'package:path_provider/path_provider.dart';

Future<String> plexDocumentsPath() async {
  return (await getApplicationDocumentsDirectory()).path;
}

Future<String> plexCachePath() async {
  return (await getApplicationCacheDirectory()).path;
}

String plexAbsolutePath(String path) => File(path).absolute.path;

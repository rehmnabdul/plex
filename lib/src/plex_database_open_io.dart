import 'package:plex/plex_compat/plex_fs.dart';
import 'package:sembast/sembast_io.dart';

Future<Database> openPlexDatabase(String dbName) async {
  final String dir = await plexCachePath();
  return databaseFactoryIo.openDatabase('$dir/$dbName');
}

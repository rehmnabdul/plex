import 'package:sembast_web/sembast_web.dart';

Future<Database> openPlexDatabase(String dbName) {
  return databaseFactoryWeb.openDatabase(dbName);
}

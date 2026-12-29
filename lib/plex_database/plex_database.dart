import 'package:plex/plex_database/plex_collection.dart';
import 'package:plex/plex_database/plex_database_open.dart';
import 'package:plex/plex_database/plex_entity.dart';
import 'package:plex/plex_database/plex_entity_collection.dart';
import 'package:sembast/sembast.dart';

/// Configuration used to open a [PlexDb] instance.
class PlexDbConfig {
  String dbName;

  PlexDbConfig(this.dbName);
}

/// Local Sembast database. Uses a file on IO platforms and IndexedDB on web.
class PlexDb {
  bool get initialized => _initialized;

  final PlexDbConfig _dbConfig;
  var _initialized = false;
  Database? _database;

  PlexDb._(this._dbConfig);

  static Future<PlexDb> initialize(PlexDbConfig dbConfig) async {
    var plexDb = PlexDb._(dbConfig);
    await plexDb._openDatabase();
    return plexDb;
  }

  Future _openDatabase() async {
    _database = await openPlexDatabase(_dbConfig.dbName);
    _initialized = true;
  }

  Future<void> closeDatabase() async {
    await _database?.close();
    _database = null;
  }

  PlexCollection getCollection(String name) {
    return PlexCollection(name, _database!);
  }

  PlexEntityCollection<T> getEntityCollection<T extends PlexEntity>(
    String name, {
    required T Function(Map<String, dynamic> map) fromJson,
    required Map<String, dynamic> Function(T entity) toJson,
  }) {
    return PlexEntityCollection(name, _database!, fromJson, toJson);
  }
}

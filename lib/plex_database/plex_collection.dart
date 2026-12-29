import 'package:sembast/sembast.dart';
import 'package:sembast/utils/value_utils.dart';

/// Untyped Sembast store wrapper used by `PlexDb.getCollection`.
class PlexCollection {
  static const String idKey = "entityId";

  @Deprecated('Use idKey')
  // ignore: constant_identifier_names
  static const String ID_KEY = idKey;
  final String name;
  final Database _database;
  final StoreRef _collection;

  PlexCollection(this.name, this._database)
    : _collection = intMapStoreFactory.store(name);

  Future insert(Map<String, dynamic> record) async {
    if (record.containsKey(idKey) && record[idKey] != null) {
      throw Exception(
        "'entityId' must be 'null' to insert the record in collection",
      );
    }
    var entityId = await _collection.generateKey(_database);
    record[idKey] = entityId;
    await _collection.record(entityId).add(_database, record);
  }

  Future insertAll(List<Map<String, dynamic>> records) async {
    if (records.any((e) => e.containsKey(idKey) && e[idKey] != null)) {
      throw Exception(
        "'entityId' must be 'null' to insert the record in collection",
      );
    }
    for (var element in records) {
      await insert(element);
    }
  }

  Future update(Map<String, dynamic> record) async {
    if (!record.containsKey(idKey) || record[idKey] == null) {
      throw Exception("'entityId' must be not be 'null'");
    }
    final finder = Finder(filter: Filter.byKey(record[idKey] as int));
    await _collection.update(_database, record, finder: finder);
  }

  Future delete(Map<String, dynamic> record) async {
    if (!record.containsKey(idKey) || record[idKey] == null) {
      throw Exception("'entityId' must be not be 'null'");
    }
    await deleteById(record[idKey] as int);
  }

  Future deleteById(int id) async {
    final finder = Finder(filter: Filter.byKey(id));
    await _collection.delete(_database, finder: finder);
  }

  Future<Map<String, dynamic>?> getById(int id) async {
    final recordSnapshot = await _collection.find(
      _database,
      finder: Finder(filter: Filter.byKey(id)),
    );
    if (recordSnapshot.isEmpty) return null;
    var entity = recordSnapshot.first.value as Map<String, dynamic>;
    return Map<String, dynamic>.from(entity);
  }

  Future<List<Map<String, dynamic>>> getAll() async {
    final recordSnapshot = await _collection.find(_database);
    return recordSnapshot.map((snapshot) {
      var entity = snapshot.value as Map<String, dynamic>;
      return cloneMap(entity);
    }).toList();
  }

  Future<List<Map<String, dynamic>>> find({int? limit, int? offset}) async {
    final recordSnapshot = await _collection.find(
      _database,
      finder: Finder(limit: limit, offset: offset),
    );
    return recordSnapshot.map((snapshot) {
      var map = cloneMap(snapshot.value as Map<String, dynamic>);
      map[idKey] = snapshot.key as int?;
      return map;
    }).toList();
  }
}

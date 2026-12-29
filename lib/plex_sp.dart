import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// This class allow user to save and get persistent data
class PlexSp {
  static const loggedInUser = "PLEX_LOGGED_IN_USER";
  static const rememberUsers = "PLEX_REMEMBER_USERS_LIST";

  SharedPreferences? _prefs;

  Future initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Clears the cached [SharedPreferences] instance so tests can re-init.
  @visibleForTesting
  void resetForTest() {
    _prefs = null;
  }

  static PlexSp instance = PlexSp._();

  PlexSp._();

  ///Check weather the key exists or not
  bool hasKey(String key) {
    return _prefs!.containsKey(key);
  }

  ///Get the string value against a key
  String? getString(String key) {
    return _prefs?.getString(key);
  }

  ///Get the boolean value against a key
  bool? getBool(String key) {
    return _prefs?.getBool(key);
  }

  ///Get the int value against a key
  int? getInt(String key) {
    return _prefs?.getInt(key);
  }

  ///Get the `List<String>` value against a key
  List<String>? getList(String key) {
    return _prefs?.getStringList(key);
  }

  ///Set the string value against a key
  Future<bool> setString(String key, String? value) {
    if (value == null) {
      return _prefs!.remove(key);
    }
    return _prefs!.setString(key, value);
  }

  ///Set the boolean value against a key
  Future<bool> setBool(String key, bool? value) {
    if (value == null) {
      return _prefs!.remove(key);
    }
    return _prefs!.setBool(key, value);
  }

  ///Set the int value against a key
  Future<bool> setInt(String key, int? value) {
    if (value == null) {
      return _prefs!.remove(key);
    }
    return _prefs!.setInt(key, value);
  }

  ///Set the `List<String>` value against a key
  Future<bool> setList(String key, List<String>? value) {
    if (value == null) {
      return _prefs!.remove(key);
    }
    return _prefs!.setStringList(key, value);
  }
}

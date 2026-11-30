import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Prefs {
  const Prefs(this._store);

  final SharedPreferences _store;

  String? getString(String key) => _store.getString(key);

  bool? getBool(String key) => _store.getBool(key);

  Future<void> setString(String key, String value) =>
      _store.setString(key, value);

  Future<void> setBool(String key, bool value) => _store.setBool(key, value);

  Future<void> remove(String key) => _store.remove(key);
}

final prefsProvider = FutureProvider<Prefs>(
  (ref) async => Prefs(await SharedPreferences.getInstance()),
);

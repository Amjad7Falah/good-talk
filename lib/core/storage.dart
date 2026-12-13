import 'package:shared_preferences/shared_preferences.dart';

/// Where the app keeps its data. A server can replace the local version later
/// without changing the screens. Tests use a version that can fail on purpose.
abstract interface class KeyValueStorage {
  Future<String?> read(String key);

  /// Throws if the value could not be saved.
  Future<void> write(String key, String value);
}

class LocalStorage implements KeyValueStorage {
  final _preferences = SharedPreferencesAsync();

  @override
  Future<String?> read(String key) => _preferences.getString(key);

  @override
  Future<void> write(String key, String value) =>
      _preferences.setString(key, value);
}

import 'package:shared_preferences/shared_preferences.dart';

abstract class OldStorage {
  Future<void> put(String key, String value);
  Future<String?> get(String key);
}

class PrefsAdapter implements OldStorage {
  @override
  Future<void> put(String key, String value) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(key, value);
  }

  @override
  Future<String?> get(String key) async {
    final p = await SharedPreferences.getInstance();
    return p.getString(key);
  }
}

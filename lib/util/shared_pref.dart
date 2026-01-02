import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight wrapper around SharedPreferences with type-safe helpers.
/// Call [Pref.init()] once (e.g., in main) to warm up the instance.
/// If you forget, methods will still work (they lazy-init), just a tiny
/// overhead on the first call.
class SharedPref {
  static SharedPreferences? _prefs;

  /// Optionally pre-initialize to avoid the first-call await.
  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Internal getter that lazy-inits if needed
  static Future<SharedPreferences> _get() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  // ===== String =====
  static Future<bool> setString(String key, String value) async {
    final p = await _get();
    return p.setString(key, value);
  }

  static Future<String> getString(String key, {String? defaultValue}) async {
    final p = await _get();
    return p.getString(key) ?? defaultValue ?? '';
  }

  // ===== Int =====
  static Future<bool> setInt(String key, int value) async {
    final p = await _get();
    return p.setInt(key, value);
  }

  static Future<int?> getInt(String key, {int? defaultValue}) async {
    final p = await _get();
    return p.getInt(key) ?? defaultValue;
  }

  // ===== Bool =====
  static Future<bool> setBool(String key, bool value) async {
    final p = await _get();
    return p.setBool(key, value);
  }

  static Future<bool> getBool(String key, {bool? defaultValue}) async {
    final p = await _get();
    return p.getBool(key) ?? defaultValue ?? false;
  }

  // ===== Double =====
  static Future<bool> setDouble(String key, double value) async {
    final p = await _get();
    return p.setDouble(key, value);
  }

  static Future<double?> getDouble(String key, {double? defaultValue}) async {
    final p = await _get();
    return p.getDouble(key) ?? defaultValue;
  }

  // ===== List<String> =====
  static Future<bool> setStringList(String key, List<String> value) async {
    final p = await _get();
    return p.setStringList(key, value);
  }

  static Future<List<String>?> getStringList(
      String key, {
        List<String>? defaultValue,
      }) async {
    final p = await _get();
    return p.getStringList(key) ?? defaultValue;
  }

  // ===== Utilities =====
  static Future<bool> remove(String key) async {
    final p = await _get();
    return p.remove(key);
  }

  static Future<bool> containsKey(String key) async {
    final p = await _get();
    return p.containsKey(key);
  }

  static Future<bool> clear() async {
    final p = await _get();
    return p.clear();
  }

  /// Convenience: namespaced keys (optional usage)
  static String ns(String namespace, String key) => '$namespace::$key';
}
